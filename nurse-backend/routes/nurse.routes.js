const express = require("express")
const router = express.Router()
const nurseController = require("../controllers/nurse.controller")
const { verifyToken } = require("../middleware/auth.middleware")
const upload = require("../middleware/upload.middleware")

// Apply authentication middleware to all routes
router.use(verifyToken)

// Get nurse profile
router.get("/profile", nurseController.getNurseProfile)

// Update nurse profile
router.put("/profile", upload.single("nurse_image"), nurseController.updateNurseProfile)

module.exports = router
