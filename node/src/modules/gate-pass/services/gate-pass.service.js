const crypto = require('crypto');
const mongoose = require('mongoose');

const gatePassRepository = require('../repositories/gate-pass.repository');
const Flat = require('../../flat/flat.model');

const createError = (message, statusCode) => {
    const error = new Error(message);
    error.statusCode = statusCode;
    return error;
};

const validateObjectId = (id, fieldName) => {
    if (!mongoose.Types.ObjectId.isValid(id)) {
        throw createError(`Invalid ${fieldName}`, 400);
    }
};

// Interpret date and time as Indian Standard Time.
const calculateExpiry = (visitDate, startTime, validFor) => {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(visitDate)) {
        throw createError('Visit date must be in YYYY-MM-DD format', 400);
    }

    const start = new Date(
        `${visitDate}T${startTime}:00+05:30`
    );

    if (
        Number.isNaN(start.getTime()) ||
        start.toISOString().slice(0, 10) !== visitDate
    ) {
        throw createError('Invalid visit date or start time', 400);
    }

    return new Date(start.getTime() + validFor * 60 * 60 * 1000);
};

const generateUniquePasscode = async (societyId) => {
    for (let attempt = 0; attempt < 10; attempt++) {
        const passcode = crypto.randomInt(100000, 1000000).toString();

        const existing = await gatePassRepository.findByPasscode(
            passcode,
            societyId
        );

        if (!existing) return passcode;
    }

    throw createError('Unable to generate a unique passcode. Try again.', 500);
};

const generateGatePassId = () => {
    const date = new Date().toISOString().slice(0, 10).replace(/-/g, '');
    const suffix = crypto.randomBytes(3).toString('hex').toUpperCase();

    return `MG-GP-${date}-${suffix}`;
};

const getOwnedFlat = async (flatId, societyId) => {
    validateObjectId(flatId, 'flat ID');

    const flat = await Flat.findOne({
        _id: flatId,
        societyId
    });

    if (!flat) {
        throw createError('Destination flat not found', 404);
    }

    return flat;
};

// Update expired status whenever a pass is accessed.
const refreshPassStatus = async (pass) => {
    if (!pass) return pass;

    const shouldExpire =
        pass.approvalStatus === 'rejected' ||
        new Date() >= new Date(pass.expiresAt);

    if (shouldExpire && pass.gatePassStatus !== 'expired') {
        return await gatePassRepository.updateById(
            pass._id,
            pass.societyId,
            { gatePassStatus: 'expired' }
        );
    }

    return pass;
};

const createGatePass = async ({
    userId,
    societyId,
    role,
    flatId,
    visitorType,
    visitorName,
    contactNumber,
    visitDate,
    startTime,
    validFor,
    accessLocation,
    visitPurpose
}) => {
    const flat = await getOwnedFlat(flatId, societyId);

    if (role === 'flatOwner' && flat.ownerId?.toString() !== userId) {
        throw createError(
            'You can only create a pass for your own flat',
            403
        );
    }

    if (role === 'guard' && !flat.ownerId) {
        throw createError(
            'Cannot create a gate pass for a vacant flat',
            400
        );
    }

    const expiresAt = calculateExpiry(
        visitDate,
        startTime,
        validFor
    );

    const passcode = await generateUniquePasscode(societyId);

    const approvalStatus = role === 'flatOwner'
        ? 'approved'
        : 'pending';

    const gatePassStatus =
        approvalStatus === 'rejected' || new Date() >= expiresAt
            ? 'expired'
            : 'active';

    return await gatePassRepository.create({
        gatePassId: generateGatePassId(),
        passcode,
        societyId,
        createdBy: userId,
        createdByRole: role,
        flatId,
        visitorType,
        visitorName,
        contactNumber,
        visitDate,
        startTime,
        validFor,
        expiresAt,
        accessLocation,
        visitPurpose,
        approvalStatus,
        approvedBy: role === 'flatOwner' ? userId : null,
        approvedAt: role === 'flatOwner' ? new Date() : null,
        gatePassStatus
    });
};

const getMyPasses = async (userId, societyId) => {
    const flats = await Flat.find({
        ownerId: userId,
        societyId
    }).select('_id');

    const flatIds = flats.map((flat) => flat._id);

    const passes = await gatePassRepository.findByFlats(
        flatIds,
        societyId
    );

    const updatedPasses = [];

    for (const pass of passes) {
        updatedPasses.push(await refreshPassStatus(pass));
    }

    return updatedPasses;
};

const getPendingApprovals = async (userId, societyId) => {
    const flats = await Flat.find({
        ownerId: userId,
        societyId
    }).select('_id');

    const flatIds = flats.map((flat) => flat._id);

    const passes = await gatePassRepository.findPendingApprovals(
        flatIds,
        societyId
    );

    const updatedPasses = [];

    for (const pass of passes) {
        updatedPasses.push(await refreshPassStatus(pass));
    }

    return updatedPasses.filter(
        (pass) =>
            pass.approvalStatus === 'pending' &&
            pass.gatePassStatus === 'active'
    );
};

const getAllGatePasses = async (societyId) => {
    const passes = await gatePassRepository.findAllBySociety(societyId);

    const updatedPasses = [];

    for (const pass of passes) {
        updatedPasses.push(await refreshPassStatus(pass));
    }

    return updatedPasses;
};

const searchGatePass = async (passcode, societyId) => {
    const pass = await gatePassRepository.findByPasscode(
        passcode,
        societyId
    );

    if (!pass) {
        throw createError('Gate pass not found', 404);
    }

    return await refreshPassStatus(pass);
};

const updateApproval = async ({
    id,
    societyId,
    userId,
    status
}) => {
    validateObjectId(id, 'gate pass ID');

    const pass = await gatePassRepository.findById(id, societyId);

    if (!pass) {
        throw createError('Gate pass not found', 404);
    }

    const destinationOwnerId = pass.flatId?.ownerId?._id
        ? pass.flatId.ownerId._id.toString()
        : pass.flatId?.ownerId?.toString();

    if (!destinationOwnerId || destinationOwnerId !== String(userId)) {
        throw createError(
            'Only the destination Flat Owner can approve or reject this pass',
            403
        );
    }

    if (pass.approvalStatus !== 'pending') {
        throw createError(
            'Only pending gate passes can be approved or rejected',
            400
        );
    }

    if (new Date() >= new Date(pass.expiresAt)) {
        await refreshPassStatus(pass);
        throw createError(
            'This gate pass has expired and can no longer be approved',
            400
        );
    }

    const now = new Date();

    const updateData = {
        approvalStatus: status,
        approvedBy: userId,
        approvedAt: now,
        gatePassStatus:
            status === 'rejected' || now >= new Date(pass.expiresAt)
                ? 'expired'
                : 'active'
    };

    const updatedPass = await gatePassRepository.updateIfPending(
        id,
        societyId,
        updateData
    );

    if (!updatedPass) {
        throw createError(
            'Gate pass approval status has already changed',
            409
        );
    }

    return updatedPass;
};

const checkOutGatePass = async ({ id, societyId }) => {
    validateObjectId(id, 'gate pass ID');

    let pass = await gatePassRepository.findById(id, societyId);

    if (!pass) {
        throw createError('Gate pass not found', 404);
    }

    pass = await refreshPassStatus(pass);

    if (pass.approvalStatus !== 'approved') {
        throw createError(
            'Only approved gate passes can be checked out',
            400
        );
    }

    if (!pass.checkedIn) {
        throw createError(
            'This visitor has not been checked in',
            400
        );
    }

    if (pass.gatePassStatus !== 'active') {
        throw createError(
            'This gate pass is already expired',
            400
        );
    }

    const updatedPass = await gatePassRepository.updateIfCheckedIn(
        id,
        societyId,
        {
            gatePassStatus: 'expired'
        }
    );

    if (!updatedPass) {
        throw createError(
            'This gate pass has already been checked out or expired',
            409
        );
    }

    return updatedPass;
};

const checkInGatePass = async ({
    id,
    societyId,
    guardId
}) => {
    validateObjectId(id, 'gate pass ID');

    let pass = await gatePassRepository.findById(id, societyId);

    if (!pass) {
        throw createError('Gate pass not found', 404);
    }

    pass = await refreshPassStatus(pass);

    if (pass.approvalStatus !== 'approved') {
        throw createError(
            'Only approved gate passes can be checked in',
            400
        );
    }

    if (pass.gatePassStatus !== 'active') {
        throw createError('This gate pass has expired', 400);
    }

    const now = new Date();
    const validFrom = new Date(
        `${pass.visitDate}T${pass.startTime}:00+05:30`
    );
    const validUntil = new Date(pass.expiresAt);

    if (Number.isNaN(validFrom.getTime()) ||
        Number.isNaN(validUntil.getTime())) {
        throw createError('Invalid gate pass validity period', 400);
    }

    if (now < validFrom) {
        throw createError(
            'This gate pass is not valid yet. Entry is allowed from the scheduled start time.',
            400
        );
    }

    if (now >= validUntil) {
        await refreshPassStatus(pass);
        throw createError('This gate pass has expired', 400);
    }

    if (pass.checkedIn) {
        throw createError('This visitor has already checked in', 409);
    }

    const updatedPass = await gatePassRepository.updateIfNotCheckedIn(
        id,
        societyId,
        {
            checkedIn: true,
            checkedInBy: guardId,
            checkedInAt: now
        }
    );

    if (!updatedPass) {
        throw createError(
            'This gate pass has already been checked in',
            409
        );
    }

    return updatedPass;
};

const deleteGatePass = async ({ id, societyId }) => {
    validateObjectId(id, 'gate pass ID');

    const deletedPass = await gatePassRepository.deleteById(
        id,
        societyId
    );

    if (!deletedPass) {
        throw createError('Gate pass not found', 404);
    }

    return deletedPass;
};

module.exports = {
    createGatePass,
    getMyPasses,
    getPendingApprovals,
    getAllGatePasses,
    deleteGatePass,
    searchGatePass,
    updateApproval,
    checkInGatePass,
    checkOutGatePass
};
