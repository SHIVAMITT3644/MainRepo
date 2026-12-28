
const express = require('express');
const validate = require('../middlewares/validate');

const router = express.Router();

// ================= MIDDLEWARES =================

const {
    authenticate,
    authorize
} = require('../middlewares/auth.middleware');


// ================= SOCIETY MODULE =================

const societyController = require('../modules/society/controllers/society.controller');

const {
    createSocietySchema,
    updateSocietySchema
} = require('../modules/society/validators/society.validation');

router.route('/societies')
    .post(validate(createSocietySchema), societyController.createSociety)
    .get(societyController.getAllSocieties);

router.route('/societies/:id')
    .get(societyController.getSocietyById)
    .patch(validate(updateSocietySchema), societyController.updateSociety)
    .delete(societyController.deleteSociety);


// ================= ANNOUNCEMENT MODULE =================

const announcementController = require('../modules/announcement/controllers/announcement.controller');

const {
    createAnnouncementSchema,
    updateAnnouncementSchema
} = require('../modules/announcement/validators/announcement.validation');

router.route('/announcements')
    .post(validate(createAnnouncementSchema), announcementController.createAnnouncement)
    .get(announcementController.getAllAnnouncements);

router.route('/announcements/:id')
    .get(announcementController.getAnnouncementById)
    .patch(validate(updateAnnouncementSchema), announcementController.updateAnnouncement)
    .delete(announcementController.deleteAnnouncement);


// ================= SERVICE MODULE =================

const serviceController = require('../modules/service/controllers/service.controller');

const providerController = require('../modules/service/controllers/service-provider.controller');

const {
    createServiceSchema,
    updateServiceSchema,
    createProviderSchema,
    updateProviderSchema,
    addRatingSchema
} = require('../modules/service/validators/service.validation');

// Service categories
router.route('/services')
    .post(validate(createServiceSchema), serviceController.createService)
    .get(serviceController.getAllServices);

router.route('/services/:id')
    .get(serviceController.getServiceById)
    .patch(validate(updateServiceSchema), serviceController.updateService)
    .delete(serviceController.deleteService);


// Service providers
router.route('/service-providers')
    .post(validate(createProviderSchema), providerController.createProvider)
    .get(providerController.getAllProviders);

router.get(
    '/service-providers/by-service/:serviceId',
    providerController.getProvidersByService
);

router.route('/service-providers/:id')
    .get(providerController.getProviderById)
    .patch(validate(updateProviderSchema), providerController.updateProvider)
    .delete(providerController.deleteProvider);

router.post(
    '/service-providers/:id/ratings',
    validate(addRatingSchema),
    providerController.addRating
);


// ================= USER AUTHENTICATION =================

const authController = require('../modules/user/controllers/auth.controller');

const {
    loginSchema
} = require('../modules/user/validators/auth.validation');

// Login
router.post(
    '/auth/login',
    validate(loginSchema),
    authController.login
);


// ================= USER MANAGEMENT =================

const userController = require('../modules/user/controllers/user.controller');

const {
    createUserSchema,
    updateUserSchema
} = require('../modules/user/validators/user.validation');

// Only authenticated admins can manage users
router.route('/users')
    .post(
        authenticate,
        authorize('admin'),
        validate(createUserSchema),
        userController.createUser
    )
    .get(
        authenticate,
        authorize('admin'),
        userController.getAllUsers
    );

router.route('/users/:id')
    .get(
        authenticate,
        authorize('admin'),
        userController.getUserById
    )
    .patch(
        authenticate,
        authorize('admin'),
        validate(updateUserSchema),
        userController.updateUser
    )
    .delete(
        authenticate,
        authorize('admin'),
        userController.deleteUser
    );


// ================= FLAT MODULE =================

const flatController = require('../modules/flat/controllers/flat.controller');

const {
    createFlatSchema,
    updateFlatSchema,
    assignFlatSchema
} = require('../modules/flat/validators/flat.validation');

// Create flat - Admin only
router.post(
    '/flats',
    authenticate,
    authorize('admin'),
    validate(createFlatSchema),
    flatController.createFlat
);

// Get all flats - Admin, Flat Owner and Guard
router.get(
    '/flats',
    authenticate,
    authorize('admin', 'flatOwner', 'guard'),
    flatController.getAllFlats
);

// Get flat by ID
router.get(
    '/flats/:id',
    authenticate,
    authorize('admin', 'flatOwner', 'guard'),
    flatController.getFlatById
);

// Assign flat to Flat Owner - Admin only
router.patch(
    '/flats/:id/assign',
    authenticate,
    authorize('admin'),
    validate(assignFlatSchema),
    flatController.assignFlat
);

// Make flat vacant - Admin only
router.patch(
    '/flats/:id/vacant',
    authenticate,
    authorize('admin'),
    flatController.makeFlatVacant
);

// Update flat details - Admin only
router.patch(
    '/flats/:id',
    authenticate,
    authorize('admin'),
    validate(updateFlatSchema),
    flatController.updateFlat
);

// Delete flat - Admin only
router.delete(
    '/flats/:id',
    authenticate,
    authorize('admin'),
    flatController.deleteFlat
);

// ================= FAMILY MEMBER MODULE =================

const familyMemberController = require('../modules/family-member/controllers/family-member.controller');

const {
    createFamilyMemberSchema,
    updateFamilyMemberSchema
} = require('../modules/family-member/validators/family-member.validation');


// ================= FAMILY MEMBER ROUTES =================

// Create family member - Admin and Flat Owner
router.post(
    '/family-members',
    authenticate,
    authorize('admin', 'flatOwner'),
    validate(createFamilyMemberSchema),
    familyMemberController.createFamilyMember
);

// Get all family members in society - Admin only
router.get(
    '/family-members',
    authenticate,
    authorize('admin'),
    familyMemberController.getAllFamilyMembers
);

// Get family members by flat - Admin and Flat Owner
router.get(
    '/family-members/by-flat/:flatId',
    authenticate,
    authorize('admin', 'flatOwner'),
    familyMemberController.getFamilyMembersByFlat
);

// Get one family member - Admin and Flat Owner
router.get(
    '/family-members/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    familyMemberController.getFamilyMemberById
);

// Update family member - Admin and Flat Owner
router.patch(
    '/family-members/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    validate(updateFamilyMemberSchema),
    familyMemberController.updateFamilyMember
);

// Delete family member - Admin and Flat Owner
router.delete(
    '/family-members/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    familyMemberController.deleteFamilyMember
);

// ================= VEHICLE MODULE =================

const vehicleController = require('../modules/vehicle/controllers/vehicle.controller');

const {
    createVehicleSchema,
    updateVehicleSchema
} = require('../modules/vehicle/validators/vehicle.validation');


// ================= VEHICLE ROUTES =================

// Create vehicle - Admin and Flat Owner
router.post(
    '/vehicles',
    authenticate,
    authorize('admin', 'flatOwner'),
    validate(createVehicleSchema),
    vehicleController.createVehicle
);

// Get all vehicles - Admin and Guard
router.get(
    '/vehicles',
    authenticate,
    authorize('admin', 'guard'),
    vehicleController.getAllVehicles
);

// Get vehicles by flat - Admin and Flat Owner
router.get(
    '/vehicles/by-flat/:flatId',
    authenticate,
    authorize('admin', 'flatOwner'),
    vehicleController.getVehiclesByFlat
);

// Get vehicle by ID - Admin and Flat Owner
router.get(
    '/vehicles/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    vehicleController.getVehicleById
);

// Update vehicle - Admin and Flat Owner
router.patch(
    '/vehicles/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    validate(updateVehicleSchema),
    vehicleController.updateVehicle
);

// Delete vehicle - Admin and Flat Owner
router.delete(
    '/vehicles/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    vehicleController.deleteVehicle
);

// ================= DOMESTIC STAFF MODULE =================

const domesticStaffController = require('../modules/domestic-staff/controllers/domestic-staff.controller');

const {
    createDomesticStaffSchema,
    updateDomesticStaffSchema
} = require('../modules/domestic-staff/validators/domestic-staff.validation');


 // ================= DOMESTIC STAFF ROUTES =================

// Create domestic staff - Admin and Flat Owner
router.post(
    '/domestic-staff',
    authenticate,
    authorize('admin', 'flatOwner'),
    validate(createDomesticStaffSchema),
    domesticStaffController.createDomesticStaff
);

// Get all domestic staff - Admin and Guard
router.get(
    '/domestic-staff',
    authenticate,
    authorize('admin', 'guard'),
    domesticStaffController.getAllDomesticStaff
);

// Get domestic staff by flat - Admin, Flat Owner and Guard
router.get(
    '/domestic-staff/by-flat/:flatId',
    authenticate,
    authorize('admin', 'flatOwner', 'guard'),
    domesticStaffController.getDomesticStaffByFlat
);

// Get one domestic staff record - Admin, Flat Owner and Guard
router.get(
    '/domestic-staff/:id',
    authenticate,
    authorize('admin', 'flatOwner', 'guard'),
    domesticStaffController.getDomesticStaffById
);

// Update domestic staff - Admin and Flat Owner
router.patch(
    '/domestic-staff/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    validate(updateDomesticStaffSchema),
    domesticStaffController.updateDomesticStaff
);

// Delete domestic staff - Admin and Flat Owner
router.delete(
    '/domestic-staff/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    domesticStaffController.deleteDomesticStaff
);


// ================= STAFF ATTENDANCE MODULE =================

const attendanceController = require('../modules/staff-attendance/controllers/staff-attendance.controller');

const {
    checkInSchema
} = require('../modules/staff-attendance/validators/staff-attendance.validation');


// Guard check-in
router.post(
    '/staff-attendance/check-in',
    authenticate,
    authorize('guard'),
    validate(checkInSchema),
    attendanceController.checkIn
);

// Guard check-out
router.patch(
    '/staff-attendance/:id/check-out',
    authenticate,
    authorize('guard'),
    attendanceController.checkOut
);

// Flat Owner attendance calendar
router.get(
    '/staff-attendance/calendar',
    authenticate,
    authorize('flatOwner'),
    attendanceController.getStaffCalendar
);

// Attendance history - Admin and Flat Owner
router.get(
    '/staff-attendance',
    authenticate,
    authorize('admin', 'flatOwner'),
    attendanceController.getAllAttendance
);

// Attendance by ID - Admin and Flat Owner
router.get(
    '/staff-attendance/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    attendanceController.getAttendanceById
);

// ================= SUPPORT TICKET MODULE =================

const supportTicketController = require(
    '../modules/support-ticket/controllers/support-ticket.controller'
);

const {
    createSupportTicketSchema,
    updateSupportTicketStatusSchema
} = require(
    '../modules/support-ticket/validators/support-ticket.validation'
);

// Create ticket - Flat Owner only
router.post(
    '/support-tickets',
    authenticate,
    authorize('flatOwner'),
    validate(createSupportTicketSchema),
    supportTicketController.createSupportTicket
);

// Get my tickets - Flat Owner only
router.get(
    '/support-tickets/my-tickets',
    authenticate,
    authorize('flatOwner'),
    supportTicketController.getMyTickets
);

// Get all society tickets - Admin only
router.get(
    '/support-tickets',
    authenticate,
    authorize('admin'),
    supportTicketController.getAllTickets
);

// Get ticket by ID - Admin and Ticket Owner
router.get(
    '/support-tickets/:id',
    authenticate,
    authorize('admin', 'flatOwner'),
    supportTicketController.getSupportTicketById
);

// Update ticket status - Admin only
router.patch(
    '/support-tickets/:id/status',
    authenticate,
    authorize('admin'),
    validate(updateSupportTicketStatusSchema),
    supportTicketController.updateSupportTicketStatus
);



// ================= GATE PASS MODULE =================

const gatePassController = require(
    '../modules/gate-pass/controllers/gate-pass.controller'
);

const {
    createGatePassSchema,
    updateGatePassApprovalSchema
} = require(
    '../modules/gate-pass/validators/gate-pass.validation'
);

// Create gate pass - Flat Owner and Guard
router.post(
    '/gate-passes',
    authenticate,
    authorize('flatOwner', 'guard'),
    validate(createGatePassSchema),
    gatePassController.createGatePass
);

// Get passes created by logged-in Flat Owner
router.get(
    '/gate-passes/my-passes',
    authenticate,
    authorize('flatOwner'),
    gatePassController.getMyPasses
);

// Get pending passes for the logged-in Flat Owner's flats
router.get(
    '/gate-passes/pending-approvals',
    authenticate,
    authorize('flatOwner'),
    gatePassController.getPendingApprovals
);

// Search pass by six-digit passcode - Guard only
router.get(
    '/gate-passes/search',
    authenticate,
    authorize('guard'),
    gatePassController.searchGatePass
);

// Get all society gate passes - Admin and Guard
router.get(
    '/gate-passes',
    authenticate,
    authorize('admin', 'guard'),
    gatePassController.getAllGatePasses
);

// Permanently delete a gate pass - Admin only
router.delete(
    '/gate-passes/:id',
    authenticate,
    authorize('admin'),
    gatePassController.deleteGatePass
);

// Approve or reject - Destination Flat Owner only
router.patch(
    '/gate-passes/:id/approval',
    authenticate,
    authorize('flatOwner'),
    validate(updateGatePassApprovalSchema),
    gatePassController.updateApproval
);

// Check in visitor - Guard only
router.patch(
    '/gate-passes/:id/check-in',
    authenticate,
    authorize('guard'),
    gatePassController.checkInGatePass
);

// Check out visitor - Guard only
router.patch(
    '/gate-passes/:id/check-out',
    authenticate,
    authorize('guard'),
    gatePassController.checkOutGatePass
);

// ================= DELIVERY MODULE =================

const deliveryController = require(
    '../modules/delivery/controllers/delivery.controller'
);

const {
    createDeliverySchema,
    updateDeliveryOtpSchema,
    updateDeliveryStatusSchema
} = require(
    '../modules/delivery/validators/delivery.validation'
);

// Create delivery - Flat Owner and Guard
router.post(
    '/deliveries',
    authenticate,
    authorize('flatOwner', 'guard'),
    validate(createDeliverySchema),
    deliveryController.createDelivery
);

// Get all deliveries for logged-in Flat Owner's flats
router.get(
    '/deliveries/my-deliveries',
    authenticate,
    authorize('flatOwner'),
    deliveryController.getMyDeliveries
);

// Get active deliveries - Guard only
router.get(
    '/deliveries',
    authenticate,
    authorize('guard'),
    deliveryController.getGuardDeliveries
);

// Add or update delivery OTP - Flat Owner only
router.patch(
    '/deliveries/:id/otp',
    authenticate,
    authorize('flatOwner'),
    validate(updateDeliveryOtpSchema),
    deliveryController.updateDeliveryOtp
);

// Update delivery status - Guard only
router.patch(
    '/deliveries/:id/status',
    authenticate,
    authorize('guard'),
    validate(updateDeliveryStatusSchema),
    deliveryController.updateDeliveryStatus
);

module.exports = router;
