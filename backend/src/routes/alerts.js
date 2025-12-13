import express from "express";
import {
    getAlerts,
    createAlert,
    updateAlert,
    deleteAlert,
} from "../controllers/alertsController.js";

const router = express.Router();

router.get("/", getAlerts);

router.post("/", createAlert);

router.put("/:id", updateAlert);

router.delete("/:id", deleteAlert);

export default router;
