const gatePassService = require('../services/gate-pass.service');

const createGatePass = async (req, res, next) => {
    try {
        const gatePass = await gatePassService.createGatePass({
            userId: req.user.userId,
            societyId: req.user.societyId,
            role: req.user.role,
            ...req.body
        });

        res.status(201).json({
            success: true,
            message: 'Gate pass created successfully',
            data: gatePass
        });
    } catch (error) {
        next(error);
    }
};

const getMyPasses = async (req, res, next) => {
    try {
        const passes = await gatePassService.getMyPasses(
            req.user.userId,
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: passes.length,
            data: passes
        });
    } catch (error) {
        next(error);
    }
};

const getPendingApprovals = async (req, res, next) => {
    try {
        const passes = await gatePassService.getPendingApprovals(
            req.user.userId,
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: passes.length,
            data: passes
        });
    } catch (error) {
        next(error);
    }
};

const getAllGatePasses = async (req, res, next) => {
    try {
        const passes = await gatePassService.getAllGatePasses(
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            count: passes.length,
            data: passes
        });
    } catch (error) {
        next(error);
    }
};

const searchGatePass = async (req, res, next) => {
    try {
        const { passcode } = req.query;

        if (!/^[0-9]{6}$/.test(passcode || '')) {
            return res.status(400).json({
                success: false,
                message: 'Enter a valid 6-digit passcode'
            });
        }

        const pass = await gatePassService.searchGatePass(
            passcode,
            req.user.societyId
        );

        res.status(200).json({
            success: true,
            data: pass
        });
    } catch (error) {
        next(error);
    }
};

const updateApproval = async (req, res, next) => {
    try {
        const pass = await gatePassService.updateApproval({
            id: req.params.id,
            societyId: req.user.societyId,
            userId: req.user.userId,
            status: req.body.status
        });

        res.status(200).json({
            success: true,
            message: `Gate pass ${req.body.status} successfully`,
            data: pass
        });
    } catch (error) {
        next(error);
    }
};

const checkOutGatePass = async (req, res, next) => {
    try {
        const pass = await gatePassService.checkOutGatePass({
            id: req.params.id,
            societyId: req.user.societyId
        });

        res.status(200).json({
            success: true,
            message: 'Visitor checked out successfully',
            data: pass
        });
    } catch (error) {
        next(error);
    }
};

const checkInGatePass = async (req, res, next) => {
    try {
        const pass = await gatePassService.checkInGatePass({
            id: req.params.id,
            societyId: req.user.societyId,
            guardId: req.user.userId
        });

        res.status(200).json({
            success: true,
            message: 'Visitor checked in successfully',
            data: pass
        });
    } catch (error) {
        next(error);
    }
};

const deleteGatePass = async (req, res, next) => {
    try {
        await gatePassService.deleteGatePass({
            id: req.params.id,
            societyId: req.user.societyId
        });

        res.status(200).json({
            success: true,
            message: 'Gate pass deleted permanently'
        });
    } catch (error) {
        next(error);
    }
};

module.exports = {
    createGatePass,
    getMyPasses,
    getPendingApprovals,
    getAllGatePasses,
    deleteGatePass,
    searchGatePass,
    updateApproval,
    checkInGatePass,
    checkOutGatePass
};
