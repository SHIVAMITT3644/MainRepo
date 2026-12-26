const deliveryService = require('../services/delivery.service');

const createDelivery = async (req, res, next) => {
    try {
        const delivery = await deliveryService.createDelivery(
            {
                userId: req.user.userId,
                societyId: req.user.societyId,
                role: req.user.role
            },
            req.body
        );

        res.status(201).json({
            success: true,
            message: 'Delivery created successfully',
            data: delivery
        });
    } catch (error) {
        next(error);
    }
};

const getMyDeliveries = async (req, res, next) => {
    try {
        const deliveries = await deliveryService.getMyDeliveries(
            req.user.userId,
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: deliveries.length,
            data: deliveries
        });
    } catch (error) {
        next(error);
    }
};

const getGuardDeliveries = async (req, res, next) => {
    try {
        const deliveries = await deliveryService.getGuardDeliveries(
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: deliveries.length,
            data: deliveries
        });
    } catch (error) {
        next(error);
    }
};

const updateDeliveryOtp = async (req, res, next) => {
    try {
        const delivery = await deliveryService.updateDeliveryOtp(
            {
                userId: req.user.userId,
                societyId: req.user.societyId
            },
            req.params.id,
            req.body.otp
        );

        res.status(200).json({
            success: true,
            message: 'Delivery OTP updated successfully',
            data: delivery
        });
    } catch (error) {
        next(error);
    }
};

const updateDeliveryStatus = async (req, res, next) => {
    try {
        const delivery = await deliveryService.updateDeliveryStatus(
            {
                userId: req.user.userId,
                societyId: req.user.societyId,
                role: req.user.role
            },
            req.params.id,
            req.body.status
        );

        res.status(200).json({
            success: true,
            message: `Delivery marked as ${req.body.status} successfully`,
            data: delivery
        });
    } catch (error) {
        next(error);
    }
};

module.exports = {
    createDelivery,
    getMyDeliveries,
    getGuardDeliveries,
    updateDeliveryOtp,
    updateDeliveryStatus
};
