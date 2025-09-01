const express = require("express");
const router = express.Router();
const visitController = require("../controllers/visit.controller.js");

router.post("/", visitController.createVisit); // ✅ Correct
router.get("/", visitController.getAllVisits);
router.get("/:id", visitController.getVisitById);
router.get("/patient/:patientId", visitController.getVisitsByPatientId);
router.put("/:id", visitController.updateVisit);

module.exports = router;
