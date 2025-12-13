// backend/src/controllers/relationsController.js
import { pool } from "../db/connection.js";

/**
 * Crear una relación (familiar/voluntario ↔ adulto mayor)
 */
export const createRelation = async (req, res) => {
  try {
    const { elder_id, supporter_id, relation_type } = req.body;

    if (!elder_id || !supporter_id || !relation_type) {
      return res.status(400).json({ error: "elder_id, supporter_id y relation_type son requeridos" });
    }

    const validTypes = ["relative", "volunteer"];
    if (!validTypes.includes(relation_type)) {
      return res.status(400).json({ error: "relation_type inválido" });
    }

    const result = await pool.query(
      `INSERT INTO relations (elder_id, supporter_id, relation_type)
       VALUES ($1, $2, $3)
       RETURNING *`,
      [elder_id, supporter_id, relation_type]
    );

    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.error("Error creando relación:", err);
    res.status(500).json({ error: "Error creando relación" });
  }
};

/**
 * Obtener TODAS las relaciones
 */
export const getRelations = async (req, res) => {
  try {
    const result = await pool.query(
      `SELECT r.*, 
              ue.full_name AS elder_name,
              us.full_name AS supporter_name
       FROM relations r
       JOIN users ue ON r.elder_id = ue.id
       JOIN users us ON r.supporter_id = us.id
       ORDER BY r.created_at DESC`
    );

    res.json(result.rows);
  } catch (err) {
    console.error("Error obteniendo relaciones:", err);
    res.status(500).json({ error: "Error obteniendo relaciones" });
  }
};

/**
 * Obtener todas las relaciones de un adulto mayor
 */
export const getRelationsByElder = async (req, res) => {
  try {
    const { elder_id } = req.params;

    const result = await pool.query(
      `SELECT r.*, u.full_name AS supporter_name, u.role AS supporter_role
       FROM relations r
       JOIN users u ON r.supporter_id = u.id
       WHERE r.elder_id = $1`,
      [elder_id]
    );

    res.json(result.rows);
  } catch (err) {
    console.error("Error obteniendo relaciones del adulto mayor:", err);
    res.status(500).json({ error: "Error obteniendo relaciones del adulto mayor" });
  }
};

/**
 * Obtener adultos mayores asignados a un voluntario/familiar
 */
export const getEldersBySupporter = async (req, res) => {
  try {
    const { supporter_id } = req.params;

    const result = await pool.query(
      `SELECT r.*, u.full_name AS elder_name
       FROM relations r
       JOIN users u ON r.elder_id = u.id
       WHERE r.supporter_id = $1`,
      [supporter_id]
    );

    res.json(result.rows);
  } catch (err) {
    console.error("Error obteniendo adultos mayores:", err);
    res.status(500).json({ error: "Error obteniendo adultos mayores del usuario" });
  }
};

/**
 * Cambiar estado: pending → accepted/rejected
 */
export const updateRelationStatus = async (req, res) => {
  try {
    const { id } = req.params;
    const { status } = req.body;

    const validStatus = ["pending", "accepted", "rejected"];
    if (!validStatus.includes(status)) {
      return res.status(400).json({ error: "status inválido" });
    }

    const result = await pool.query(
      `UPDATE relations
       SET status = $1
       WHERE id = $2
       RETURNING *`,
      [status, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Relación no encontrada" });
    }

    res.json(result.rows[0]);
  } catch (err) {
    console.error("Error actualizando relación:", err);
    res.status(500).json({ error: "Error actualizando relación" });
  }
};

/**
 * Eliminar una relación
 */
export const deleteRelation = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await pool.query(
      `DELETE FROM relations WHERE id = $1 RETURNING *`,
      [id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Relación no encontrada" });
    }

    res.json({ message: "Relación eliminada correctamente", relation: result.rows[0] });
  } catch (err) {
    console.error("Error eliminando relación:", err);
    res.status(500).json({ error: "Error eliminando relación" });
  }
};

// Crear una solicitud de relación buscando al usuario por cédula (national_id)
export const requestRelation = async (req, res) => {
  try {
    const { elder_id, supporter_national_id, relation_type } = req.body;

    if (!elder_id || !supporter_national_id || !relation_type) {
      return res.status(400).json({ error: "elder_id, supporter_national_id y relation_type son requeridos" });
    }

    // validar tipo
    const validTypes = ["relative", "volunteer"];
    if (!validTypes.includes(relation_type)) {
      return res.status(400).json({ error: "relation_type inválido" });
    }

    // buscar supporter por national_id
    const supRes = await pool.query(
      `SELECT id, full_name, role FROM users WHERE national_id = $1`,
      [supporter_national_id]
    );

    if (supRes.rows.length === 0) {
      return res.status(404).json({ error: "Usuario (por cédula) no encontrado" });
    }

    const supporter_id = supRes.rows[0].id;

    // evitar duplicados: ya exista una relación entre elder y supporter (cualquier estado)
    const exists = await pool.query(
      `SELECT id, status FROM relations WHERE elder_id = $1 AND supporter_id = $2`,
      [elder_id, supporter_id]
    );

    if (exists.rows.length > 0) {
      return res.status(409).json({ error: "Ya existe una relación con ese usuario" , relation: exists.rows[0]});
    }

    // insertar nueva relación en estado pending
    const insert = await pool.query(
      `INSERT INTO relations (elder_id, supporter_id, relation_type, status)
       VALUES ($1, $2, $3, 'pending')
       RETURNING *`,
      [elder_id, supporter_id, relation_type]
    );

    // opcional: crear un evento en events table (si quieres) — omitido ahora

    res.status(201).json({ message: "Solicitud creada", relation: insert.rows[0] });
  } catch (err) {
    console.error("Error requestRelation:", err);
    res.status(500).json({ error: "Error creando solicitud de relación" });
  }
};
