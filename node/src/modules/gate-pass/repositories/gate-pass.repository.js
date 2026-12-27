const GatePass = require('../gate-pass.model');

const create = async (passData) => {
    return await GatePass.create(passData);
};

const findByPasscode = async (passcode, societyId) => {
    return await GatePass.findOne({
        passcode,
        societyId
    }).populate({
        path: 'flatId',
        select: 'blockNumber flatNumber ownerId',
        populate: {
            path: 'ownerId',
            select: 'name mobileNumber'
        }
    });
};

const findById = async (id, societyId) => {
    return await GatePass.findOne({
        _id: id,
        societyId
    }).populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        })
        .populate('createdBy', 'name email mobileNumber')
        .populate('approvedBy', 'name')
        .populate('checkedInBy', 'name');
};

const findByFlats = async (flatIds, societyId) => {
    return await GatePass.find({
        flatId: { $in: flatIds },
        societyId
    })
        .populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        })
        .populate('createdBy', 'name')
        .sort({ createdAt: -1 });
};

const findPendingApprovals = async (flatIds, societyId) => {
    return await GatePass.find({
        flatId: { $in: flatIds },
        societyId,
        approvalStatus: 'pending',
        gatePassStatus: 'active'
    })
        .populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        })
        .populate('createdBy', 'name')
        .sort({ createdAt: -1 });
};

const findAllBySociety = async (societyId) => {
    return await GatePass.find({ societyId })
        .populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        })
        .populate('createdBy', 'name')
        .sort({ createdAt: -1 });
};

const updateById = async (id, societyId, updateData) => {
    return await GatePass.findOneAndUpdate(
        { _id: id, societyId },
        { $set: updateData },
        {
            new: true,
            runValidators: true
        }
    )
        .populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        })
        .populate('createdBy', 'name')
        .populate('approvedBy', 'name')
        .populate('checkedInBy', 'name');
};

const updateIfPending = async (id, societyId, updateData) => {
    return await GatePass.findOneAndUpdate(
        {
            _id: id,
            societyId,
            approvalStatus: 'pending'
        },
        { $set: updateData },
        {
            new: true,
            runValidators: true
        }
    ).populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        });
};

const updateIfNotCheckedIn = async (id, societyId, updateData) => {
    return await GatePass.findOneAndUpdate(
        {
            _id: id,
            societyId,
            checkedIn: false
        },
        { $set: updateData },
        {
            new: true,
            runValidators: true
        }
    ).populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        });
};

const updateIfCheckedIn = async (id, societyId, updateData) => {
    return await GatePass.findOneAndUpdate(
        {
            _id: id,
            societyId,
            checkedIn: true,
            gatePassStatus: 'active'
        },
        { $set: updateData },
        {
            new: true,
            runValidators: true
        }
    )
        .populate({
            path: 'flatId',
            select: 'blockNumber flatNumber ownerId',
            populate: {
                path: 'ownerId',
                select: 'name mobileNumber'
            }
        })
        .populate('createdBy', 'name')
        .populate('checkedInBy', 'name');
};

const deleteById = async (id, societyId) => {
    return await GatePass.findOneAndDelete({
        _id: id,
        societyId
    });
};

module.exports = {
    create,
    findByPasscode,
    findById,
    findByFlats,
    findPendingApprovals,
    findAllBySociety,
    deleteById,
    updateById,
    updateIfPending,
    updateIfNotCheckedIn,
    updateIfCheckedIn
};
