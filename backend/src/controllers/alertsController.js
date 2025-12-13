import { pool } from "../db/connection.js";
import { fcm } from "../utils/firebase.js";

export const getAlerts = async (req, res) => {
  try {
    const result = await pool.query("SELECT * FROM alerts ORDER BY event_time DESC");
    res.json(result.rows);
  } catch (error) {
    console.error("Error fetching alerts:", error);
    res.status(500).json({ error: "Error fetching alerts" });
  }
};

export const createAlert = async (req, res) => {
  try {
    const { user_id, device_id, alert_type, coordinates, message } = req.body;

    const result = await pool.query(
      `INSERT INTO alerts (user_id, device_id, alert_type, coordinates, message)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [user_id || null, device_id || null, alert_type, coordinates || null, message || null]
    );

    const alert = result.rows[0];

    // Buscar familiares
    const relatives = await pool.query(
      `SELECT users.fcm_token
       FROM relations
       JOIN users ON users.id = relations.relative_id
       WHERE relations.elder_id = $1`,
      [user_id]
    );

    const tokens = relatives.rows
      .map(r => r.fcm_token)
      .filter(t => t);

    if (tokens.length > 0) {
      await fcm.sendMulticast({
        tokens,
        notification: {
          title: "Nueva alerta",
          body: message || "El adulto mayor ha enviado una alerta",
        },
        data: {
          alert_id: String(alert.id),
          user_id: String(alert.user_id)
        }
      });
    }

    res.status(201).json(alert);
  } catch (error) {
    console.error("Error creating alert:", error);
    res.status(500).json({ error: "Error creando alerta" });
  }
};

export const updateAlert = async (req, res) => {
  try {
    const { id } = req.params;
    const { status, message } = req.body;

    if (!status && !message) {
      return res.status(400).json({ error: "Debe enviar al menos un campo para actualizar (status o message)" });
    }

    const result = await pool.query(
      `UPDATE alerts
       SET 
         status = COALESCE($1, status),
         message = COALESCE($2, message)
       WHERE id = $3
       RETURNING *`,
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

export const deleteAlert = async (req, res) => {
  try {
    const { id } = req.params;
    const result = await pool.query("DELETE FROM alerts WHERE id = $1 RETURNING *", [id]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: "Alerta no encontrada" });
    }

    res.json({ message: "Alerta eliminada correctamente", alert: result.rows[0] });
  } catch (err) {
    console.error("Error eliminando alerta:", err);
    res.status(500).json({ error: "Error eliminando alerta" });
  }
};