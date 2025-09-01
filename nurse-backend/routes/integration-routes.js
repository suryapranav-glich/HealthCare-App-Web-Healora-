const express = require("express")
const router = express.Router()
const axios = require("axios")

// Configuration
const DOCTOR_BACKEND_URL = process.env.DOCTOR_BACKEND_URL || "http://localhost:4000"

// Helper function to communicate with doctor backend
async function callDoctorAPI(endpoint, method = "GET", data = null) {
  try {
    const url = DOCTOR_BACKEND_URL + "/api" + endpoint

    const config = {
      method: method,
      url: url,
      headers: {
        "Content-Type": "application/json",
      },
    }

    if (data) {
      config.data = data
    }

    const response = await axios(config)
    return response.data
  } catch (error) {
    console.error("Doctor API Error:", error.response ? error.response.data : error.message)
    throw error
  }
}

// Register patient (nurse app -> doctor backend)
router.post("/patients/register", async (req, res) => {
  try {
    const result = await callDoctorAPI("/patients", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to register patient",
      error: error.message,
    })
  }
})

// Create visit (nurse app -> doctor backend)
router.post("/visits/create", async (req, res) => {
  try {
    const result = await callDoctorAPI("/visits", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to create visit",
      error: error.message,
    })
  }
})

// Create prescription (nurse app -> doctor backend)
router.post("/prescriptions/create", async (req, res) => {
  try {
    const result = await callDoctorAPI("/prescriptions", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to create prescription",
      error: error.message,
    })
  }
})

// Get patients list
router.get("/patients", async (req, res) => {
  try {
    const result = await callDoctorAPI("/patients", "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to fetch patients",
      error: error.message,
    })
  }
})

// Get all nurse-registered patients
router.get("/nurse-patients", async (req, res) => {
  try {
    const result = await callDoctorAPI("/patients/nurse-registered", "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to fetch nurse-registered patients",
      error: error.message,
    })
  }
})

// Sync patient data with doctor backend
router.post("/sync/patients", async (req, res) => {
  try {
    const result = await callDoctorAPI("/sync/patients", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to sync patient data",
      error: error.message,
    })
  }
})

module.exports = router