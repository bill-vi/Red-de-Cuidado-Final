import { pool } from "../db/connection.js";
import { fcm } from "../utils/firebase.js";

/**
 * ============================
 * Obtener alertas
 * - Elder: solo sus alertas
 * - Supporter (volunteer / relative):
 *   alertas de elders con relación aceptada
 * Incluye:
 * - attended_by
 * - attended_by_name
 * ============================
 */
export const getAlerts = async (req, res) => {
  try {
    const { id, role } = req.user;

    let query;
    let params;

    if (role === "elder") {
      query = `
        SELECT 
          a.*,
          u.full_name AS attended_by_name
        FROM alerts a
        LEFT JOIN users u ON u.id = a.attended_by
        WHERE a.user_id = $1
        ORDER BY a.event_time DESC
      `;
      params = [id];
    } else {
      query = `
        SELECT 
          a.*,
          u.full_name AS attended_by_name
        FROM alerts a
        JOIN relations r ON r.elder_id = a.user_id
        LEFT JOIN users u ON u.id = a.attended_by
        WHERE r.supporter_id = $1
          AND r.status = 'accepted'
        ORDER BY a.event_time DESC
      `;
      params = [id];
    }

    const result = await pool.query(query, params);
    res.json(result.rows);
  } catch (error) {
    console.error("Error fetching alerts:", error);
    res.status(500).json({ error: "Error fetching alerts" });
  }
};

/**
 * ============================
 * Crear nueva alerta
 * Solo adultos mayores
 * ============================
 */
export const createAlert = async (req, res) => {
  try {
    const { id: user_id, role } = req.user;

    if (role !== "elder") {
      return res.status(403).json({
        error: "Solo los adultos mayores pueden crear alertas",
      });
    }

    const { device_id, alert_type, coordinates, message } = req.body;

    const coords = coordinates ? JSON.stringify(coordinates) : null;

    const result = await pool.query(
      `
      INSERT INTO alerts (user_id, device_id, alert_type, coordinates, message)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING *
      `,
      [user_id, device_id || null, alert_type, coords, message || null]
    );

    const alert = result.rows[0];

    /**
     * Buscar red de apoyo aceptada
     */
    const supporters = await pool.query(
      `
      SELECT u.fcm_token
      FROM relations r
      JOIN users u ON u.id = r.supporter_id
      WHERE r.elder_id = $1
        AND r.status = 'accepted'
        AND u.role IN ('relative', 'volunteer')
        AND u.id <> $1
        AND u.fcm_token IS NOT NULL
      `,
      [user_id]
    );

    const tokens = supporters.rows.map(r => r.fcm_token);

    if (tokens.length > 0) {
      await fcm.sendEachForMulticast({
        tokens,
        notification: {
          title: "🚨 Nueva alerta",
          body: message || "El adulto mayor ha enviado una alerta",
        },
        data: {
          alert_id: String(alert.id),
          elder_id: String(alert.user_id),
          alert_type: alert.alert_type,
        },
      });
    }

    res.status(201).json(alert);
  } catch (error) {
    console.error("Error creating alert:", error);
    res.status(500).json({ error: "Error creando alerta" });
  }
};

/**
 * ============================
 * Actualizar alerta (genérico)
 * ============================
 */
export const updateAlert = async (req, res) => {
  try {
    const { id } = req.params;
    const { status, message } = req.body;

    if (!status && !message) {
      return res.status(400).json({
        error: "Debe enviar status o message",
      });
    }

    const result = await pool.query(
      `
      UPDATE alerts
      SET
        status = COALESCE($1, status),
        message = COALESCE($2, message)
      WHERE id = $3
      RETURNING *
      `,
      [status, message, id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Alerta no encontrada" });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error("Error updating alert:", error);
    res.status(500).json({ error: "Error updating alert" });
  }
};

/**
 * ============================
 * Eliminar alerta
 * ============================
 */
export const deleteAlert = async (req, res) => {
  try {
    const { id } = req.params;

    const result = await pool.query(
      "DELETE FROM alerts WHERE id = $1 RETURNING *",
      [id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Alerta no encontrada" });
    }

    res.json({
      message: "Alerta eliminada correctamente",
      alert: result.rows[0],
    });
  } catch (error) {
    console.error("Error eliminando alerta:", error);
    res.status(500).json({ error: "Error eliminando alerta" });
  }
};

/**
 * ============================
 * Atender alerta
 * - Solo voluntarios
 * - pending → in_progress
 * - notifica al adulto mayor
 * ============================
 */
export const attendAlert = async (req, res) => {
  try {
    const alertId = req.params.id;
    const volunteerId = req.user.id;
    const role = req.user.role;

    if (role !== "volunteer") {
      return res.status(403).json({ error: "No autorizado" });
    }

    const result = await pool.query(
      `
      UPDATE alerts
      SET status = 'in_progress',
          attended_by = $1
      WHERE id = $2
        AND status = 'pending'
      RETURNING *
      `,
      [volunteerId, alertId]
    );

    if (result.rows.length === 0) {
      return res
        .status(404)
        .json({ error: "Alerta no encontrada o ya atendida" });
    }

    const alert = result.rows[0];

    /**
     * 🔔 Notificar al adulto mayor
     */
    const elderResult = await pool.query(
      "SELECT fcm_token FROM users WHERE id = $1",
      [alert.user_id]
    );

    const elderToken = elderResult.rows[0]?.fcm_token;

    if (elderToken) {
      await fcm.send({
        token: elderToken,
        notification: {
          title: "🟠 Alerta en atención",
          body: "Un voluntario ya está atendiendo tu solicitud",
        },
        data: {
          alert_id: String(alert.id),
          status: "in_progress",
        },
      });
    }

    res.json({
      message: "Alerta tomada correctamente",
      alert,
    });
  } catch (error) {
    console.error("Error atendiendo alerta:", error);
    res.status(500).json({ error: "Error interno" });
  }
};

/**
 * ============================
 * Resolver alerta
 * - Solo quien la atendió
 * - in_progress → resolved
 * ============================
 */
export const resolveAlert = async (req, res) => {
  try {
    const alertId = req.params.id;
    const userId = req.user.id;
    const role = req.user.role;

    if (role !== "volunteer") {
      return res.status(403).json({ error: "No autorizado" });
    }

    const result = await pool.query(
      `
      UPDATE alerts
      SET status = 'resolved'
      WHERE id = $1
        AND attended_by = $2
        AND status = 'in_progress'
      RETURNING *
      `,
      [alertId, userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        error: "No se puede resolver esta alerta",
      });
    }

    const alert = result.rows[0];

    /**
     * 🔔 Notificar al adulto mayor
     */
    const elderResult = await pool.query(
      "SELECT fcm_token FROM users WHERE id = $1",
      [alert.user_id]
    );

    const elderToken = elderResult.rows[0]?.fcm_token;

    if (elderToken) {
      await fcm.send({
        token: elderToken,
        notification: {
          title: "✅ Alerta atendida",
          body: "Tu alerta fue atendida correctamente",
        },
        data: {
          alert_id: String(alert.id),
          status: "resolved",
        },
      });
    }

    res.json({
      message: "Alerta resuelta correctamente",
      alert,
    });
  } catch (error) {
    console.error("Error resolviendo alerta:", error);
    res.status(500).json({ error: "Error interno" });
  }
};
