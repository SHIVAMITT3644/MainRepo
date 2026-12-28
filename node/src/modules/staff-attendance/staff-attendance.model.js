const mongoose = require('mongoose');

const staffAttendanceSchema = new mongoose.Schema(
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

        staffId: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'DomesticStaff',
            required: true
        },

        attendanceDate: {
            type: Date,
            required: true
        },

        status: {
            type: String,
            enum: ['present', 'absent'],
            required: true,
            default: 'absent'
        },

        markedIn: {
            type: Boolean,
            default: false
        },

        markedOut: {
            type: Boolean,
            default: false
        },

        entryTime: {
            type: Date,
            default: null
        },

        exitTime: {
            type: Date,
            default: null
        },

        markedBy: {
            type: mongoose.Schema.Types.ObjectId,
            ref: 'User',
            required: true
        },

        markedByName: {
            type: String,
            required: true,
            trim: true
        },

        markedByEmployeeId: {
            type: String,
            required: true,
            trim: true
        }
    },
    {
        timestamps: true
    }
);

// One attendance record per staff member, per flat, per day.
staffAttendanceSchema.index(
    {
        societyId: 1,
        flatId: 1,
        staffId: 1,
        attendanceDate: 1
    },
    {
        unique: true
    }
);

const StaffAttendance = mongoose.model(
    'StaffAttendance',
    staffAttendanceSchema
);

module.exports = StaffAttendance;
