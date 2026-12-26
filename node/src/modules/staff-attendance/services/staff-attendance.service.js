const mongoose = require('mongoose');

const attendanceRepository = require('../repositories/staff-attendance.repository');
const DomesticStaff = require('../../domestic-staff/domestic-staff.model');
const Flat = require('../../flat/flat.model');

const createError = (message, statusCode) => {
    const error = new Error(message);
    error.statusCode = statusCode;
    return error;
};

const validateObjectId = (id, fieldName = 'ID') => {
    if (!mongoose.Types.ObjectId.isValid(id)) {
        throw createError(`Invalid ${fieldName}`, 400);
    }
};

const getIndiaStartOfDay = () => {
    const indiaDate = new Intl.DateTimeFormat('en-CA', {
        timeZone: 'Asia/Kolkata',
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
    }).format(new Date());

    const [year, month, day] = indiaDate.split('-').map(Number);

    return new Date(
        Date.UTC(year, month - 1, day) - (5.5 * 60 * 60 * 1000)
    );
};

const getIndiaDateTime = () => new Date();

const validateGuardFlatAndStaff = async (societyId, attendanceData) => {
    validateObjectId(attendanceData.flatId, 'flat ID');
    validateObjectId(attendanceData.staffId, 'staff ID');

    const flat = await Flat.findOne({
        _id: attendanceData.flatId,
        societyId,
        status: 'occupied',
        ownerId: { $ne: null }
    });

    if (!flat) {
        throw createError('Occupied flat not found in this society', 404);
    }

    const staff = await DomesticStaff.findOne({
        _id: attendanceData.staffId,
        societyId,
        flatId: attendanceData.flatId
    });

    if (!staff) {
        throw createError('Domestic staff not found for this flat', 404);
    }

    return { flat, staff };
};

// Guard check-in
const checkIn = async (societyId, user, attendanceData) => {
    if (user.role !== 'guard') {
        throw createError('Only guards can mark staff attendance', 403);
    }

    await validateGuardFlatAndStaff(societyId, attendanceData);

    const attendanceDate = getIndiaStartOfDay();
    const entryTime = getIndiaDateTime();

    try {
        return await attendanceRepository.createAttendance({
            societyId,
            flatId: attendanceData.flatId,
            staffId: attendanceData.staffId,
            attendanceDate,
            status: 'present',
            markedIn: true,
            markedOut: false,
            entryTime,
            exitTime: null,
            markedBy: user.userId,
            markedByName: user.name,
            markedByEmployeeId: user.employeeId
        });
    } catch (error) {
        if (error.code === 11000) {
            throw createError(
                'Attendance has already been checked in for this staff member in this flat today',
                409
            );
        }

        throw error;
    }
};

// Guard check-out
const checkOut = async (attendanceId, societyId, user) => {
    if (user.role !== 'guard') {
        throw createError('Only guards can mark staff check-out', 403);
    }

    validateObjectId(attendanceId, 'attendance ID');

    const attendance = await attendanceRepository.findAll(societyId, {
        _id: attendanceId
    });

    if (!attendance.length) {
        throw createError('Attendance record not found', 404);
    }

    const record = attendance[0];

    if (!record.markedIn) {
        throw createError('Staff must be checked in before check-out', 400);
    }

    if (record.markedOut) {
        throw createError('Staff has already been checked out', 409);
    }

    const updatedAttendance = await attendanceRepository.checkOut(
        attendanceId,
        societyId,
        getIndiaDateTime()
    );

    if (!updatedAttendance) {
        throw createError('Attendance has already been checked out', 409);
    }

    return updatedAttendance;
};

// Admin sees all attendance.
// Flat Owner sees attendance only for their own flats.
const getAllAttendance = async (societyId, user, filters = {}) => {
    if (!['admin', 'flatOwner'].includes(user.role)) {
        throw createError('You are not authorized to view attendance history', 403);
    }

    if (user.role === 'admin') {
        return await attendanceRepository.findAll(societyId, filters);
    }

    const ownedFlats = await Flat.find({
        societyId,
        ownerId: user.userId
    }).select('_id');

    const ownedFlatIds = ownedFlats.map(flat => flat._id);

    if (filters.flatId) {
        validateObjectId(filters.flatId, 'flat ID');

        const ownsRequestedFlat = ownedFlatIds.some(
            id => id.toString() === filters.flatId
        );

        if (!ownsRequestedFlat) {
            throw createError('You can only view attendance for your own flats', 403);
        }
    }

    return await attendanceRepository.findAll(societyId, {
        ...filters,
        flatId: { $in: ownedFlatIds }
    });
};

const getAttendanceById = async (id, societyId, user) => {
    if (!['admin', 'flatOwner'].includes(user.role)) {
        throw createError('You are not authorized to view attendance history', 403);
    }

    validateObjectId(id, 'attendance ID');

    const attendance = await attendanceRepository.findById(id, societyId);

    if (!attendance) {
        throw createError('Attendance record not found', 404);
    }

    if (user.role === 'flatOwner') {
        const ownsFlat = await Flat.exists({
            _id: attendance.flatId._id,
            societyId,
            ownerId: user.userId
        });

        if (!ownsFlat) {
            throw createError('You can only view attendance for your own flats', 403);
        }
    }

    return attendance;
};

// Flat Owner calendar for one staff member in one flat.
const getStaffCalendar = async (societyId, user, filters) => {
    if (user.role !== 'flatOwner') {
        throw createError('Only flat owners can view staff attendance calendars', 403);
    }

    validateObjectId(filters.staffId, 'staff ID');
    validateObjectId(filters.flatId, 'flat ID');

    const flat = await Flat.findOne({
        _id: filters.flatId,
        societyId,
        ownerId: user.userId
    });

    if (!flat) {
        throw createError('You can only view attendance for your own flats', 403);
    }

    const staff = await DomesticStaff.findOne({
        _id: filters.staffId,
        flatId: filters.flatId,
        societyId
    });

    if (!staff) {
        throw createError('Domestic staff not found for this flat', 404);
    }

    const month = Number(filters.month);
    const year = Number(filters.year);

    if (
        !Number.isInteger(month) || month < 1 || month > 12 ||
        !Number.isInteger(year) || year < 2000 || year > 2100
    ) {
        throw createError('Valid month and year are required', 400);
    }

    const joinedDate = new Date(staff.joinedAt);

    // Calendar month boundaries in India Standard Time.
    const monthStart = new Date(
        Date.UTC(year, month - 1, 1) - (5.5 * 60 * 60 * 1000)
    );

    const monthEnd = new Date(
        Date.UTC(year, month, 1) - (5.5 * 60 * 60 * 1000)
    );

    const joinedIndiaDate = new Intl.DateTimeFormat('en-CA', {
        timeZone: 'Asia/Kolkata',
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
    }).format(joinedDate);

    const [joinedYear, joinedMonth, joinedDay] =
        joinedIndiaDate.split('-').map(Number);

    const joinedBoundary = new Date(
        Date.UTC(joinedYear, joinedMonth - 1, joinedDay) -
        (5.5 * 60 * 60 * 1000)
    );

    const attendance = await attendanceRepository.findMonthlyAttendance(
        filters.staffId,
        filters.flatId,
        societyId,
        monthStart,
        monthEnd
    );

    return {
        staff,
        registrationDate: joinedIndiaDate,
        month,
        year,
        attendance: attendance.filter(
            record => record.attendanceDate >= joinedBoundary
        )
    };
};

module.exports = {
    checkIn,
    checkOut,
    getAllAttendance,
    getAttendanceById,
    getStaffCalendar
};
