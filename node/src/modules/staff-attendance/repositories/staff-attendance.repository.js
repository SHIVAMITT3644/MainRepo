const StaffAttendance = require('../staff-attendance.model');

const createAttendance = async (attendanceData) => {
    return await StaffAttendance.create(attendanceData);
};

const findTodayAttendance = async (staffId, flatId, attendanceDate, societyId) => {
    return await StaffAttendance.findOne({
        staffId,
        flatId,
        societyId,
        attendanceDate
    });
};

const checkOut = async (attendanceId, societyId, exitTime) => {
    return await StaffAttendance.findOneAndUpdate(
        {
            _id: attendanceId,
            societyId,
            markedIn: true,
            markedOut: false
        },
        {
            $set: {
                markedOut: true,
                exitTime
            }
        },
        {
            new: true,
            runValidators: true
        }
    );
};

const findAll = async (societyId, filters = {}) => {
    return await StaffAttendance.find({
        societyId,
        ...filters
    })
        .populate('flatId', 'blockNumber flatNumber')
        .populate('staffId', 'name mobileNumber workType joinedAt')
        .sort({ attendanceDate: -1, createdAt: -1 });
};

const findById = async (attendanceId, societyId) => {
    return await StaffAttendance.findOne({
        _id: attendanceId,
        societyId
    })
        .populate('flatId', 'blockNumber flatNumber')
        .populate('staffId', 'name mobileNumber workType joinedAt');
};

const findByFlatAndDate = async (flatId, attendanceDate, societyId) => {
    return await StaffAttendance.find({
        flatId,
        societyId,
        attendanceDate
    })
        .populate('staffId', 'name mobileNumber workType joinedAt')
        .sort({ createdAt: -1 });
};

const findByStaff = async (staffId, societyId, filters = {}) => {
    return await StaffAttendance.find({
        staffId,
        societyId,
        ...filters
    })
        .populate('flatId', 'blockNumber flatNumber')
        .sort({ attendanceDate: -1 });
};

const findMonthlyAttendance = async (
    staffId,
    flatId,
    societyId,
    startDate,
    endDate
) => {
    return await StaffAttendance.find({
        staffId,
        flatId,
        societyId,
        attendanceDate: {
            $gte: startDate,
            $lt: endDate
        }
    }).sort({ attendanceDate: 1 });
};

module.exports = {
    createAttendance,
    findTodayAttendance,
    checkOut,
    findAll,
    findById,
    findByFlatAndDate,
    findByStaff,
    findMonthlyAttendance
};
