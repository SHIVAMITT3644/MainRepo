const Joi = require('joi');

const createSupportTicketSchema = Joi.object({
    flatId: Joi.string()
        .hex()
        .length(24)
        .required(),

    title: Joi.string()
        .trim()
        .min(3)
        .max(150)
        .required(),

    description: Joi.string()
        .trim()
        .min(10)
        .max(2000)
        .required()
});

const updateSupportTicketStatusSchema = Joi.object({
    status: Joi.string()
        .valid('resolved', 'rejected')
        .required()
}).min(1);

module.exports = {
    createSupportTicketSchema,
    updateSupportTicketStatusSchema
};
