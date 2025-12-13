import { pool } from "../db/connection.js";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";

export const loginUser = async (req, res) => {
  const { national_id, password } = req.body;

  if (!national_id || !password) {
    return res.status(400).json({ error: "Cédula y contraseña son requeridas" });
  }

  try {
    const result = await pool.query(
      "SELECT id, full_name, role, password_hash FROM users WHERE national_id = $1",
      [national_id]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: "Credenciales inválidas" });
    }

    const user = result.rows[0];
    const isMatch = await bcrypt.compare(password, user.password_hash);

    if (!isMatch) {
      return res.status(401).json({ error: "Credenciales inválidas" });
    }

    // -------------- GENERAR TOKEN JWT ----------------
    const token = jwt.sign(
      {
        id: user.id,
        role: user.role,
      },
      process.env.JWT_SECRET, // <--- AQUÍ SE NECESITA EL SECRET
      {
        expiresIn: process.env.JWT_EXPIRES_IN || "7d",
      }
    );

    // -------------- RESPUESTA ----------------
    res.json({
      message: "Login exitoso",
      token, // <--- IMPORTANTE
      user: {
        id: user.id,
        full_name: user.full_name,
        role: user.role,
      },
    });

  } catch (error) {
    console.error("Error en login:", error);
    res.status(500).json({ error: "Error interno en el servidor" });
  }
};
