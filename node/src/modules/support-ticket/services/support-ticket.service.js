const crypto = require('crypto');
const mongoose = require('mongoose');
const supportTicketRepository = require('../repositories/support-ticket.repository');
const Flat = require('../../flat/flat.model');

const createSupportTicket = async ({ userId, societyId, flatId, title, description }) => {
    if (!mongoose.Types.ObjectId.isValid(flatId)) {
        const error = new Error('Invalid flat ID');
        error.statusCode = 400;
        throw error;
    }

    const flat = await Flat.findOne({
        _id: flatId,
        ownerId: userId,
        societyId
    });

    if (!flat) {
        const error = new Error('Selected flat does not belong to your account');
        error.statusCode = 403;
        throw error;
    }

    const ticketId = `MG-${new Date().toISOString().slice(0, 10).replace(/-/g, '')}-${crypto.randomBytes(3).toString('hex').toUpperCase()}`;

    return await supportTicketRepository.create({
        ticketId,
        userId,
        societyId,
        flatId,
        title,
        description,
        status: 'pending'
    });
};

const getMyTickets = async (userId, societyId) => {
    return await supportTicketRepository.findByUser(userId, societyId);
};

const getAllTickets = async (societyId) => {
    return await supportTicketRepository.findAllBySociety(societyId);
};

const getSupportTicketById = async (id, societyId) => {
    if (!mongoose.Types.ObjectId.isValid(id)) {
        const error = new Error('Invalid ticket ID');
        error.statusCode = 400;
        throw error;
    }

    const ticket = await supportTicketRepository.findById(id, societyId);

    if (!ticket) {
        const error = new Error('Support ticket not found');
        error.statusCode = 404;
        throw error;
    }

    return ticket;
};

const updateSupportTicketStatus = async (id, societyId, status) => {
    if (!mongoose.Types.ObjectId.isValid(id)) {
        const error = new Error('Invalid ticket ID');
        error.statusCode = 400;
        throw error;
    }

    const ticket = await supportTicketRepository.findById(id, societyId);

    if (!ticket) {
        const error = new Error('Support ticket not found');
        error.statusCode = 404;
        throw error;
    }

    if (ticket.status !== 'pending') {
        const error = new Error('Only pending tickets can be updated');
        error.statusCode = 400;
        throw error;
    }

    const updatedTicket = await supportTicketRepository.updateStatus(
        id,
        societyId,
        status
    );

    if (!updatedTicket) {
        const error = new Error('Ticket status could not be updated');
        error.statusCode = 409;
        throw error;
    }

    return updatedTicket;
};

module.exports = {
    createSupportTicket,
    getMyTickets,
    getAllTickets,
    getSupportTicketById,
    updateSupportTicketStatus
};
