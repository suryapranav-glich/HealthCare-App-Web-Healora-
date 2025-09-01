const express = require("express")
const router = express.Router()
const patientController = require("../controllers/patient.controller")
const { verifyToken } = require("../middleware/auth.middleware")
const upload = require("../middleware/upload.middleware")

// Apply authentication middleware to all routes
router.use(verifyToken)

// Get all patients
router.get("/", patientController.getAllPatients)

// Get today's patients (patients with visits today)
router.get("/today", patientController.getTodayPatients)

// Search patients
router.get("/search", patientController.searchPatients)

// Get patient profile image
router.get("/:id/profile-image", patientController.getPatientProfileImage)

// Get patient ID proof image
router.get("/:id/id-proof", patientController.getPatientIdProof)

// Get lab report image
router.get("/:patientId/lab-reports/:reportId", patientController.getLabReport)

// Get prescription image
router.get("/prescriptions/:prescriptionId/image", patientController.getPrescriptionImage)

// Get patient by ID
router.get("/:id", patientController.getPatientById)

// Create new patient
router.post(
  "/",
  upload.fields([
    { name: "profile_image", maxCount: 1 },
    { name: "id_proof_image", maxCount: 1 },
  ]),
  patientController.createPatient,
)

// Update patient
router.put(
  "/:id",
  upload.fields([
    { name: "profile_image", maxCount: 1 },
    { name: "id_proof_image", maxCount: 1 },
  ]),
  patientController.updatePatient,
)

// Delete patient
router.delete("/:id", patientController.deletePatient)

module.exports = router
