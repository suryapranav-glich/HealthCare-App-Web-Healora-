const express = require("express")
const router = express.Router()
const axios = require("axios")
const FormData = require("form-data")

// Configuration - Update these URLs to match your setup
const DOCTOR_API_BASE_URL = process.env.DOCTOR_API_URL || "http://localhost:3000/api"

// Helper function to make requests to doctor website API
async function makeApiRequest(endpoint, method = "GET", data = null, customHeaders = {}) {
  try {
    const url = DOCTOR_API_BASE_URL + endpoint

    const headers = {
      "Content-Type": "application/json",
    }

    // Merge custom headers
    Object.assign(headers, customHeaders)

    const config = {
      method: method,
      url: url,
      headers: headers,
    }

    if (data) {
      config.data = data
    }

    const response = await axios(config)
    return response.data
  } catch (error) {
    console.error("API Request Error:", error.response ? error.response.data : error.message)
    throw error
  }
}

// Patient registration
router.post("/patients/register", async (req, res) => {
  try {
    const result = await makeApiRequest("/mobile/patients/register", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to register patient",
      error: error.message,
    })
  }
})

// Nurse login
router.post("/nurses/login", async (req, res) => {
  try {
    const result = await makeApiRequest("/mobile/nurses/login", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Login failed",
      error: error.message,
    })
  }
})

// Create visit
router.post("/visits/create", async (req, res) => {
  try {
    const result = await makeApiRequest("/mobile/visits/create", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to create visit",
      error: error.message,
    })
  }
})

// Create prescription
router.post("/prescriptions/create", async (req, res) => {
  try {
    const result = await makeApiRequest("/mobile/prescriptions/create", "POST", req.body)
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
router.get("/patients/list", async (req, res) => {
  try {
    let endpoint = "/mobile/patients/list"
    if (Object.keys(req.query).length > 0) {
      const queryString = new URLSearchParams(req.query).toString()
      endpoint = endpoint + "?" + queryString
    }
    const result = await makeApiRequest(endpoint, "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to fetch patients",
      error: error.message,
    })
  }
})

// Upload lab report
router.post("/lab-reports/upload", async (req, res) => {
  try {
    const result = await makeApiRequest("/mobile/lab-reports/upload", "POST", req.body)
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to upload lab report",
      error: error.message,
    })
  }
})

// Get patient details
router.get("/patients/:id", async (req, res) => {
  try {
    const patientId = req.params.id
    const endpoint = "/patients/" + patientId
    const result = await makeApiRequest(endpoint, "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to fetch patient details",
      error: error.message,
    })
  }
})

// Get patient visits
router.get("/patients/:id/visits", async (req, res) => {
  try {
    const patientId = req.params.id
    const endpoint = "/visits/patient/" + patientId
    const result = await makeApiRequest(endpoint, "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to fetch patient visits",
      error: error.message,
    })
  }
})

// Get patient prescriptions
router.get("/patients/:id/prescriptions", async (req, res) => {
  try {
    const patientId = req.params.id
    const endpoint = "/prescriptions/patient/" + patientId
    const result = await makeApiRequest(endpoint, "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to fetch patient prescriptions",
      error: error.message,
    })
  }
})

// Sync data
router.get("/sync", async (req, res) => {
  try {
    const result = await makeApiRequest("/mobile/sync", "GET")
    res.json(result)
  } catch (error) {
    res.status(500).json({
      success: false,
      message: "Failed to sync data",
      error: error.message,
    })
  }
})

// Health check endpoint
router.get("/health", (req, res) => {
  res.json({
    success: true,
    message: "Mobile API is running",
    timestamp: new Date().toISOString(),
  })
})

module.exports = router