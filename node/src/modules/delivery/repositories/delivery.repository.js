const Delivery = require('../delivery.model');

const create = (deliveryData) => {
    return Delivery.create(deliveryData);
};

const findById = (deliveryId) => {
    return Delivery.findById(deliveryId)
        .populate('flatId', 'blockNumber flatNumber ownerId')
        .populate('createdBy', 'name')
        .populate('deliveredBy', 'name');
};

const findByFlats = (flatIds, societyId) => {
    return Delivery.find({
        flatId: { $in: flatIds },
        societyId
    })
        .populate('flatId', 'blockNumber flatNumber')
        .populate('createdBy', 'name')
        .populate('deliveredBy', 'name')
        .sort({ createdAt: -1 });
};

const findActiveBySociety = (societyId) => {
    return Delivery.find({
        societyId,
        deliveryStatus: { $ne: 'delivered' }
    })
        .populate('flatId', 'blockNumber flatNumber')
        .populate('createdBy', 'name')
        .populate('deliveredBy', 'name')
        .sort({ createdAt: -1 });
};

const updateById = (deliveryId, updateData) => {
    return Delivery.findByIdAndUpdate(
        deliveryId,
        updateData,
        {
            new: true,
            runValidators: true
        }
    )
        .populate('flatId', 'blockNumber flatNumber')
        .populate('createdBy', 'name')
        .populate('deliveredBy', 'name');
};

const updateOtpById = (deliveryId, otp) => {
    return Delivery.findByIdAndUpdate(
        deliveryId,
        { otp },
        {
            new: true,
            runValidators: true
        }
    )
        .populate('flatId', 'blockNumber flatNumber')
        .populate('createdBy', 'name')
        .populate('deliveredBy', 'name');
};

const updateStatus = (deliveryId, updateData) => {
    return Delivery.findOneAndUpdate(
        {
            _id: deliveryId,
            deliveryStatus: updateData.deliveryStatus === 'at_gate'
                ? 'upcoming'
                : 'at_gate'
        },
        updateData,
        {
            new: true,
            runValidators: true
        }
    )
        .populate('flatId', 'blockNumber flatNumber')
        .populate('createdBy', 'name')
        .populate('deliveredBy', 'name');
};

module.exports = {
    create,
    findById,
    findByFlats,
    findActiveBySociety,
    updateById,
    updateOtpById,
    updateStatus
};
