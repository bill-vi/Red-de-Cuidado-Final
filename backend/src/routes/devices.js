import express from "express";
import { createDeviceAlert } from "../controllers/devicesController.js";

const router = express.Router();

router.post("/alert", createDeviceAlert);

export default router;
