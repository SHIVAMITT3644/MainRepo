const mongoose = require('mongoose');

const gatePassSchema = new mongoose.Schema(
    {
        gatePassId: {
            type: String,
            required: true,
            unique: true,
            trim: true
        },
        passcode: {
            type: String,
            required: true,
            unique: true,
            match: /^[0-9]{6}$/
        },
        societyId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'Society',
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
        flatId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'Flat',
            required: true
        },
        visitorType: {
            type: String,
            enum: ['guest', 'driver', 'technician', 'worker'],
            required: true
        },
        visitorName: {
            type: String,
            required: true,
            trim: true,
            maxlength: 100
        },
        contactNumber: {
            type: String,
            required: true,
            trim: true,
            match: /^[0-9]{10,15}$/
        },
        visitDate: {
            type: String,
            required: true
        },
        startTime: {
            type: String,
            required: true,
            match: /^([01][0-9]|2[0-3]):[0-5][0-9]$/
        },
        validFor: {
            type: Number,
            required: true,
            min: 1,
            max: 72
        },
        expiresAt: {
            type: Date,
            required: true
        },
        accessLocation: {
            type: String,
            enum: ['flat', 'lobby'],
            required: true
        },
        visitPurpose: {
            type: String,
            required: true,
            trim: true,
            maxlength: 300
        },
        approvalStatus: {
            type: String,
            enum: ['pending', 'approved', 'rejected'],
            required: true
        },
        approvedBy: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            default: null
        },
        approvedAt: {
            type: Date,
            default: null
        },
        checkedIn: {
            type: Boolean,
            default: false
        },
        checkedInBy: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            default: null
        },
        checkedInAt: {
            type: Date,
            default: null
        },
        gatePassStatus: {
            type: String,
            enum: ['active', 'expired'],
            default: 'active',
            required: true
        }
    },
    {
        timestamps: true
    }
);

gatePassSchema.index({ societyId: 1, createdAt: -1 });
gatePassSchema.index({ flatId: 1, approvalStatus: 1 });
gatePassSchema.index({ passcode: 1, societyId: 1 });

const GatePass = mongoose.model('GatePass', gatePassSchema);

module.exports = GatePass;
