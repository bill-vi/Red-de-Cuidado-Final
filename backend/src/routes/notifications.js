import express from "express";
import { sendTestNotification } from "../controllers/notificationsController.js";

const router = express.Router();

router.post("/test", sendTestNotification);

export default router;
