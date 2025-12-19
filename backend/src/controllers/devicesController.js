// controllers/deviceController.js
import { pool } from "../db/connection.js";

export const createDeviceAlert = async (req, res) => {
  try {
    const { device_code, alert_type, lat, lng } = req.body;

    if (!device_code || !alert_type) {
      return res.status(400).json({ error: "Datos incompletos" });
    }

    const deviceResult = await pool.query(
      "SELECT id, owner_id FROM devices WHERE device_code = $1",
      [device_code]
    );

    if (deviceResult.rowCount === 0) {
      return res.status(404).json({ error: "Dispositivo no registrado" });
    }

    const device = deviceResult.rows[0];

    await pool.query(
      `INSERT INTO alerts (user_id, device_id, alert_type, coordinates)
       VALUES ($1, $2, $3, $4)`,
      [
        device.owner_id,
        device.id,
        alert_type,
        `${lat},${lng}`
      ]
    );

    res.json({ status: "ok" });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Error interno" });
  }
};
