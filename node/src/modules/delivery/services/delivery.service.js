const Flat = require('../../flat/flat.model');
const deliveryRepository = require('../repositories/delivery.repository');

const createDelivery = async (user, data) => {
    const flat = await Flat.findOne({
        _id: data.flatId,
        societyId: user.societyId
    });

    if (!flat) {
        throw new Error('Flat not found in your society');
    }

    if (user.role === 'flatOwner') {
        if (flat.ownerId?.toString() !== user.userId) {
            throw new Error('You are not authorized to create delivery for this flat');
        }
    }

    if (user.role === 'guard' && flat.status !== 'occupied') {
        throw new Error('Delivery can only be created for an occupied flat');
    }

    const deliveryData = {
        societyId: user.societyId,
        flatId: flat._id,
        createdBy: user.userId,
        createdByRole: user.role,
        companyName: data.companyName,
        orderId: data.orderId,
        otp: data.otp || null,
        deliveryPersonName: data.deliveryPersonName || null,
        deliveryStatus: user.role === 'guard' ? 'at_gate' : 'upcoming'
    };

    return deliveryRepository.create(deliveryData);
};

const getMyDeliveries = async (userId, societyId) => {
    const flats = await Flat.find({
        ownerId: userId,
        societyId
    }).select('_id');

    const flatIds = flats.map((flat) => flat._id);

    if (!flatIds.length) {
        return [];
    }

    return deliveryRepository.findByFlats(flatIds, societyId);
};

const getGuardDeliveries = async (societyId) => {
    return deliveryRepository.findActiveBySociety(societyId);
};

const updateDeliveryOtp = async (user, deliveryId, otp) => {
    const delivery = await deliveryRepository.findById(deliveryId);

    if (!delivery) {
        throw new Error('Delivery not found');
    }

    if (delivery.societyId.toString() !== user.societyId) {
        throw new Error('Delivery does not belong to your society');
    }

    if (delivery.flatId.ownerId?.toString() !== user.userId) {
        throw new Error('You are not authorized to update this delivery OTP');
    }

    if (delivery.deliveryStatus === 'delivered') {
        throw new Error('OTP cannot be updated after delivery');
    }

    return deliveryRepository.updateOtpById(deliveryId, otp);
};

const updateDeliveryStatus = async (user, deliveryId, status) => {
    const delivery = await deliveryRepository.findById(deliveryId);

    if (!delivery) {
        throw new Error('Delivery not found');
    }

    if (delivery.societyId.toString() !== user.societyId) {
        throw new Error('Delivery does not belong to your society');
    }

    if (status === 'at_gate' && delivery.deliveryStatus !== 'upcoming') {
        throw new Error('Only upcoming deliveries can be marked as at gate');
    }

    if (status === 'delivered' && delivery.deliveryStatus !== 'at_gate') {
        throw new Error('Only deliveries at gate can be marked as delivered');
    }

    const updateData = {
        deliveryStatus: status
    };

    if (status === 'delivered') {
        updateData.deliveredBy = user.userId;
        updateData.deliveredAt = new Date();
    }

    return deliveryRepository.updateStatus(deliveryId, updateData);
};

module.exports = {
    createDelivery,
    getMyDeliveries,
    getGuardDeliveries,
    updateDeliveryOtp,
    updateDeliveryStatus
};
