const supportTicketService = require('../services/support-ticket.service');

const createSupportTicket = async (req, res, next) => {
    try {
        const ticket = await supportTicketService.createSupportTicket({
            userId: req.user.userId,
            societyId: req.user.societyId,
            flatId: req.body.flatId,
            title: req.body.title,
            description: req.body.description
        });

        res.status(201).json({
            success: true,
            message: 'Support ticket created successfully',
            data: ticket
        });
    } catch (error) {
        next(error);
    }
};

const getMyTickets = async (req, res, next) => {
    try {
        const tickets = await supportTicketService.getMyTickets(
            req.user.userId,
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: tickets.length,
            data: tickets
        });
    } catch (error) {
        next(error);
    }
};

const getAllTickets = async (req, res, next) => {
    try {
        const tickets = await supportTicketService.getAllTickets(
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: tickets.length,
            data: tickets
        });
    } catch (error) {
        next(error);
    }
};

const getSupportTicketById = async (req, res, next) => {
    try {
        const ticket = await supportTicketService.getSupportTicketById(
            req.params.id,
            req.user.societyId
        );

        if (
            req.user.role === 'flatOwner' &&
            ticket.userId?._id?.toString() !== req.user.userId
        ) {
            return res.status(403).json({
                success: false,
                message: 'You are not authorized to view this ticket'
            });
        }

        res.status(200).json({
            success: true,
            data: ticket
        });
    } catch (error) {
        next(error);
    }
};

const updateSupportTicketStatus = async (req, res, next) => {
    try {
        const ticket = await supportTicketService.updateSupportTicketStatus(
            req.params.id,
            req.user.societyId,
            req.body.status
        );

        res.status(200).json({
            success: true,
            message: 'Support ticket status updated successfully',
            data: ticket
        });
    } catch (error) {
        next(error);
    }
};

module.exports = {
    createSupportTicket,
    getMyTickets,
    getAllTickets,
    getSupportTicketById,
    updateSupportTicketStatus
};
