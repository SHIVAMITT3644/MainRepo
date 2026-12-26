const mongoose = require('mongoose');

const deliverySchema = new mongoose.Schema(
    {
        societyId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'Society',
            required: true
        },
        flatId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'Flat',
            required: true
        },
        createdBy: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            required: true
        },
        createdByRole: {
            type: String,
            enum: ['flatOwner', 'guard'],
            required: true
        },
        companyName: {
            type: String,
            required: true,
            trim: true,
            maxlength: 100
        },
        orderId: {
            type: String,
            required: true,
            trim: true,
            maxlength: 100
        },
        deliveryPersonName: {
            type: String,
            trim: true,
            maxlength: 100,
            default: null
        },
        otp: {
            type: String,
            trim: true,
            default: null
        },
        deliveryStatus: {
            type: String,
            enum: ['upcoming', 'at_gate', 'delivered'],
            required: true,
            default: 'upcoming'
        },
        deliveredBy: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            default: null
        },
        deliveredAt: {
            type: Date,
            default: null
        }
    },
    {
        timestamps: true
    }
);

deliverySchema.index({ societyId: 1, createdAt: -1 });
deliverySchema.index({ flatId: 1, deliveryStatus: 1 });
deliverySchema.index({ societyId: 1, deliveryStatus: 1 });

const Delivery = mongoose.model('Delivery', deliverySchema);

module.exports = Delivery;
