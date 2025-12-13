import express from "express";
import { loginUser } from "../controllers/authController.js";
import { requireAuth } from "../middleware/authMiddleware.js";

const router = express.Router();

router.post("/login", loginUser);

// 🔥 nueva ruta para Flutter (autologin)
router.get("/me", requireAuth, (req, res) => {
  res.json({
    id: req.user.id,
    role: req.user.role,
  });
});

export default router;
