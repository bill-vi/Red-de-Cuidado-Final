import express from "express";
import {
  getAlerts,
  createAlert,
  updateAlert,
  deleteAlert,
  attendAlert,
  resolveAlert,
} from "../controllers/alertsController.js";

import { requireAuth } from "../middleware/authMiddleware.js";

const router = express.Router();

// Obtener alertas (usuario autenticado)
router.get("/", requireAuth, getAlerts);

// Crear alerta (adulto mayor autenticado)
router.post("/", requireAuth, createAlert);

// Actualizar alerta
router.put("/:id", requireAuth, updateAlert);

// Eliminar alerta
router.delete("/:id", requireAuth, deleteAlert);

router.put("/:id/attend", requireAuth, attendAlert);

router.put("/:id/resolve", requireAuth, resolveAlert);

export default router;
