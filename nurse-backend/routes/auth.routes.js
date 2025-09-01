const express = require("express")
const router = express.Router()
const authController = require("../controllers/auth.controller")
const { verifyToken } = require("../middleware/auth.middleware")

// Login
router.post("/login", authController.login)

// Forgot password
router.post("/forgot-password", authController.forgotPassword)

// Reset password
router.post("/reset-password", authController.resetPassword)

// Change password (requires authentication)
router.post("/change-password", verifyToken, authController.changePassword)

module.exports = router
