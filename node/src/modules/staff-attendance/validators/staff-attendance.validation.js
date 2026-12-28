const Joi = require('joi');

const checkInSchema = Joi.object({
    flatId: Joi.string()
        .hex()
        .length(24)
        .required(),

    staffId: Joi.string()
        .hex()
        .length(24)
        .required()
}).unknown(false);

module.exports = {
    checkInSchema
};
