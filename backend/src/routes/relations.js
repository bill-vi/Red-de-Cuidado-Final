import express from "express";
import {
  createRelation,
  getRelations,
  getRelationsByElder,
  getEldersBySupporter,
  updateRelationStatus,
  deleteRelation,
  requestRelation
} from "../controllers/relationsController.js";

const router = express.Router();

// Obtener todas las relaciones
router.get("/", getRelations);

// Obtener relaciones de un adulto mayor
router.get("/elder/:elder_id", getRelationsByElder);

// Obtener adultos mayores asociados a un voluntario/familiar
router.get("/supporter/:supporter_id", getEldersBySupporter);

router.post("/request", requestRelation);

// Crear relación
router.post("/", createRelation);

// Actualizar estado de la relación (pending → accepted/rejected)
router.put("/:id", updateRelationStatus);

// Eliminar relación
router.delete("/:id", deleteRelation);

export default router;
