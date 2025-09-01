const express = require("express")
const router = express.Router()
const prescriptionController = require("../controllers/prescription.controller")
const authMiddleware = require("../middleware/auth.middleware")

// Apply authentication middleware to all routes
router.use(authMiddleware.verifyToken)

// Get all prescriptions
router.get("/", prescriptionController.getAllPrescriptions)

// Get prescriptions for a patient
router.get("/patient/:patientId", prescriptionController.getPrescriptionsForPatient)

// Get a specific prescription
router.get("/:id", prescriptionController.getPrescriptionById)

// Get medications for a prescription
router.get("/:id/medications", prescriptionController.getMedicationsForPrescription)

// Create a new prescription
router.post("/", prescriptionController.createPrescription)

// Update a prescription
router.put("/:id", prescriptionController.updatePrescription)

// Delete a prescription
router.delete("/:id", prescriptionController.deletePrescription)

module.exports = router
