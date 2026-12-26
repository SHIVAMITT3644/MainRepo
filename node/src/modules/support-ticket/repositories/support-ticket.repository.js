const SupportTicket = require('../support-ticket.model');

const create = async (ticketData) => {
    return await SupportTicket.create(ticketData);
};

const findByUser = async (userId, societyId) => {
    return await SupportTicket.find({
        userId,
        societyId
    }).sort({ createdAt: -1 });
};

const findAllBySociety = async (societyId) => {
    return await SupportTicket.find({
        societyId
    })
        .populate('userId', 'name email mobileNumber')
        .sort({ createdAt: -1 });
};

const findById = async (id, societyId) => {
    return await SupportTicket.findOne({
        _id: id,
        societyId
    }).populate('userId', 'name email mobileNumber');
};

const updateStatus = async (id, societyId, status) => {
    return await SupportTicket.findOneAndUpdate(
        {
            _id: id,
            societyId,
            status: 'pending'
        },
        {
            $set: { status }
        },
        {
            new: true,
            runValidators: true
        }
    ).populate('userId', 'name email mobileNumber');
};

module.exports = {
    create,
    findByUser,
    findAllBySociety,
    findById,
    updateStatus
};
