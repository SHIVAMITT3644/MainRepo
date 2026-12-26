const attendanceService = require('../services/staff-attendance.service');

const parseIndiaDate = (dateString) => {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(dateString)) {
        return null;
    }

    const [year, month, day] = dateString.split('-').map(Number);
    const checkDate = new Date(Date.UTC(year, month - 1, day));

    if (
        checkDate.getUTCFullYear() !== year ||
        checkDate.getUTCMonth() !== month - 1 ||
        checkDate.getUTCDate() !== day
    ) {
        return null;
    }

    return new Date(
        Date.UTC(year, month - 1, day) - (5.5 * 60 * 60 * 1000)
    );
};

const checkIn = async (req, res, next) => {
    try {
        const attendance = await attendanceService.checkIn(
            req.user.societyId,
            req.user,
            req.body
        );

        return res.status(201).json({
            success: true,
            message: 'Staff checked in successfully',
            data: attendance
        });
    } catch (error) {
        next(error);
    }
};

const checkOut = async (req, res, next) => {
    try {
        const attendance = await attendanceService.checkOut(
            req.params.id,
            req.user.societyId,
            req.user
        );

        return res.status(200).json({
            success: true,
            message: 'Staff checked out successfully',
            data: attendance
        });
    } catch (error) {
        next(error);
    }
};

const getAllAttendance = async (req, res, next) => {
    try {
        const filters = {};

        if (req.query.flatId) {
            filters.flatId = req.query.flatId;
        }

        if (req.query.staffId) {
            filters.staffId = req.query.staffId;
        }

        if (req.query.status) {
            if (!['present', 'absent'].includes(req.query.status)) {
                return res.status(400).json({
                    success: false,
                    message: 'Status must be present or absent'
                });
            }

            filters.status = req.query.status;
        }

        if (req.query.date) {
            const attendanceDate = parseIndiaDate(req.query.date);

            if (!attendanceDate) {
                return res.status(400).json({
                    success: false,
                    message: 'Invalid date. Use YYYY-MM-DD format.'
                });
            }

            filters.attendanceDate = attendanceDate;
        }

        const attendance = await attendanceService.getAllAttendance(
            req.user.societyId,
            req.user,
            filters
        );

        return res.status(200).json({
            success: true,
            count: attendance.length,
            data: attendance
        });
    } catch (error) {
        next(error);
    }
};

const getAttendanceById = async (req, res, next) => {
    try {
        const attendance = await attendanceService.getAttendanceById(
            req.params.id,
            req.user.societyId,
            req.user
        );

        return res.status(200).json({
            success: true,
            data: attendance
        });
    } catch (error) {
        next(error);
    }
};

const getStaffCalendar = async (req, res, next) => {
    try {
        const calendar = await attendanceService.getStaffCalendar(
            req.user.societyId,
            req.user,
            {
                staffId: req.query.staffId,
                flatId: req.query.flatId,
                month: req.query.month,
                year: req.query.year
            }
        );

        return res.status(200).json({
            success: true,
            data: calendar
        });
    } catch (error) {
        next(error);
    }
};

module.exports = {
    checkIn,
    checkOut,
    getAllAttendance,
    getAttendanceById,
    getStaffCalendar
};
