import express from "express";
import {
  sendRecoveryCode,
  verifyRecoveryCode,
  resetPassword
} from "../controllers/recoveryController.js";

const router = express.Router();

router.post("/send-code", sendRecoveryCode);
router.post("/verify-code", verifyRecoveryCode);
router.post("/reset-password", resetPassword);

export default router;
