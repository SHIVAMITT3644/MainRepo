const Joi = require('joi');

const createDeliverySchema = Joi.object({
    flatId: Joi.string()
        .hex()
        .length(24)
        .required(),

    companyName: Joi.string()
        .trim()
        .min(2)
        .max(100)
        .required(),

    orderId: Joi.string()
        .trim()
        .min(1)
        .max(100)
        .required(),

    otp: Joi.string()
        .trim()
        .pattern(/^[0-9]{4,8}$/)
        .allow('', null)
        .optional(),

    deliveryPersonName: Joi.string()
        .trim()
        .max(100)
        .allow('', null)
        .optional()
});

const updateDeliveryOtpSchema = Joi.object({
    otp: Joi.string()
        .trim()
        .pattern(/^[0-9]{4,8}$/)
        .required()
});

const updateDeliveryStatusSchema = Joi.object({
    status: Joi.string()
        .valid('at_gate', 'delivered')
        .required()
});

module.exports = {
    createDeliverySchema,
    updateDeliveryOtpSchema,
    updateDeliveryStatusSchema
};
