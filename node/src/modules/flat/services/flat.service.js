
const mongoose = require('mongoose');
const flatRepository = require('../repositories/flat.repository');
const User = require('../../user/user.model');
const Society = require('../../society/society.model');
const FamilyMember = require('../../family-member/family-member.model');
const Vehicle = require('../../vehicle/vehicle.model');
const DomesticStaff = require('../../domestic-staff/domestic-staff.model');
const StaffAttendance = require('../../staff-attendance/staff-attendance.model');
const Flat = require('../flat.model');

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

const validateSociety = async (societyId) => {
    validateObjectId(societyId, 'society ID');

    const society = await Society.findById(societyId);

    if (!society) {
        throw createError('Society not found', 404);
    }
};

const validateOwner = async (ownerId, societyId) => {
    if (!ownerId) return;

    validateObjectId(ownerId, 'owner ID');

    const owner = await User.findOne({
        _id: ownerId,
        societyId,
        role: 'flatOwner',
        isActive: true
    });

    if (!owner) {
        throw createError(
            'Valid active Flat Owner not found in this society',
            404
        );
    }
};

// Create a new flat
const createFlat = async (societyId, flatData) => {
    await validateSociety(societyId);

    const existingFlat = await flatRepository.findByNumber(
        societyId,
        flatData.blockNumber,
        flatData.flatNumber
    );

    if (existingFlat) {
        throw createError(
            'This flat number already exists in this society',
            409
        );
    }

    return await flatRepository.create({
        ...flatData,
        societyId,
        ownerId: null,
        status: 'vacant'
    });
};

// Get all flats
const getAllFlats = async (societyId) => {
    await validateSociety(societyId);
    return await flatRepository.findAll(societyId);
};

// Get flats belonging to a particular owner
const getMyFlats = async (ownerId, societyId) => {
    validateObjectId(ownerId, 'owner ID');
    await validateSociety(societyId);

    return await flatRepository.findByOwner(ownerId, societyId);
};

// Get one flat
const getFlatById = async (id, societyId) => {
    validateObjectId(id, 'flat ID');
    await validateSociety(societyId);

    const flat = await flatRepository.findById(id, societyId);

    if (!flat) {
        throw createError('Flat not found', 404);
    }

    return flat;
};

// Assign a vacant flat to an owner
const assignFlat = async (id, societyId, ownerId) => {
    validateObjectId(id, 'flat ID');
    await validateSociety(societyId);
    await validateOwner(ownerId, societyId);

    const flat = await flatRepository.findById(id, societyId);

    if (!flat) {
        throw createError('Flat not found', 404);
    }

    if (flat.ownerId || flat.status === 'occupied') {
        throw createError('This flat is already occupied', 409);
    }

    return await flatRepository.updateById(id, societyId, {
        ownerId,
        status: 'occupied'
    });
};

// Remove owner and make flat vacant
const makeFlatVacant = async (id, societyId) => {
    validateObjectId(id, 'flat ID');
    await validateSociety(societyId);

    const session = await mongoose.startSession();

    try {
        await session.withTransaction(async () => {
            const flat = await Flat.findOne({
                _id: id,
                societyId
            }).session(session);

            if (!flat) {
                throw createError('Flat not found', 404);
            }

            // Delete all flat-specific attendance records first.
            await StaffAttendance.deleteMany(
                { societyId, flatId: id },
                { session }
            );

            // Delete family members belonging to this flat.
            await FamilyMember.deleteMany(
                { societyId, flatId: id },
                { session }
            );

            // Delete vehicles belonging to this flat.
            await Vehicle.deleteMany(
                { societyId, flatId: id },
                { session }
            );

            // Delete domestic staff belonging to this flat.
            await DomesticStaff.deleteMany(
                { societyId, flatId: id },
                { session }
            );

            // Preserve gate-pass records for security and audit history.
            // Only remove the flat owner assignment.
            const updatedFlat = await Flat.findOneAndUpdate(
                { _id: id, societyId },
                {
                    $set: {
                        ownerId: null,
                        status: 'vacant'
                    }
                },
                {
                    new: true,
                    runValidators: true,
                    session
                }
            );

            if (!updatedFlat) {
                throw createError('Flat not found', 404);
            }
        });

        return await flatRepository.findById(id, societyId);
    } finally {
        await session.endSession();
    }
};

// Update flat details
const updateFlat = async (id, societyId, updateData) => {
    validateObjectId(id, 'flat ID');
    await validateSociety(societyId);

    const flat = await flatRepository.findById(id, societyId);

    if (!flat) {
        throw createError('Flat not found', 404);
    }

    if (
        updateData.blockNumber ||
        updateData.flatNumber
    ) {
        const blockNumber = updateData.blockNumber || flat.blockNumber;
        const flatNumber = updateData.flatNumber || flat.flatNumber;

        const existingFlat = await flatRepository.findByNumber(
            societyId,
            blockNumber,
            flatNumber
        );

        if (
            existingFlat &&
            existingFlat._id.toString() !== id
        ) {
            throw createError(
                'This flat number already exists in this society',
                409
            );
        }
    }

    // Ownership and status must be changed only through
    // assignFlat and makeFlatVacant.
    delete updateData.ownerId;
    delete updateData.status;
    delete updateData.societyId;

    return await flatRepository.updateById(
        id,
        societyId,
        updateData
    );
};

// Delete flat
const deleteFlat = async (id, societyId) => {
    validateObjectId(id, 'flat ID');
    await validateSociety(societyId);

    const flat = await flatRepository.findById(id, societyId);

    if (!flat) {
        throw createError('Flat not found', 404);
    }

    if (flat.ownerId) {
        throw createError(
            'Cannot delete an occupied flat. Remove its owner first.',
            409
        );
    }

    return await flatRepository.deleteById(id, societyId);
};

module.exports = {
    createFlat,
    getAllFlats,
    getMyFlats,
    getFlatById,
    assignFlat,
    makeFlatVacant,
    updateFlat,
    deleteFlat
};
