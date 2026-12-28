const Joi = require('joi');

const createGatePassSchema = Joi.object({
    flatId: Joi.string().hex().length(24).required(),

    visitorType: Joi.string()
        .valid('guest', 'driver', 'technician', 'worker')
        .required(),

    visitorName: Joi.string().trim().min(2).max(100).required(),

    contactNumber: Joi.string()
        .pattern(/^[0-9]{10,15}$/)
        .required(),

    visitDate: Joi.string()
        .pattern(/^\d{4}-\d{2}-\d{2}$/)
        .required(),

    startTime: Joi.string()
        .pattern(/^([01][0-9]|2[0-3]):[0-5][0-9]$/)
        .required(),

    validFor: Joi.number().integer().min(1).max(72).required(),

    accessLocation: Joi.string()
        .valid('flat', 'lobby')
        .required(),

    visitPurpose: Joi.string().trim().min(2).max(300).required()
});

const updateGatePassApprovalSchema = Joi.object({
    status: Joi.string()
        .valid('approved', 'rejected')
        .required()
});

module.exports = {
    createGatePassSchema,
    updateGatePassApprovalSchema
};
