import { pool } from "../db/connection.js";
import bcrypt from "bcrypt";

export const getUsers = async (req, res) => {
    try {
        const result = await pool.query(
            "SELECT id, national_id, full_name, phone, role, email, created_at FROM users ORDER BY id ASC"
        );
        res.json(result.rows);
    } catch (error) {
        console.error("Error fetching users:", error);
        res.status(500).json({ error: "Error fetching users" });
    }
};

export const getUserById = async (req, res) => {
    const { id } = req.params;
    try {
        const result = await pool.query(
            "SELECT id, national_id, full_name, phone, role, email, created_at FROM users WHERE id = $1",
            [id]
        );
        if (result.rows.length === 0) {
            return res.status(404).json({ error: "User not found" });
        }
        res.json(result.rows[0]);
    } catch (error) {
        console.error("Error fetching user:", error);
        res.status(500).json({ error: "Error fetching user" });
    }
};

export const createUser = async (req, res) => {
    try {
        console.log("Datos recibidos:", req.body);

        let { national_id, full_name, phone, role, password, email } = req.body;

        if (!national_id || !full_name || !role || !password || !email) {
            console.warn("Campos requeridos faltantes");
            return res.status(400).json({ error: "Missing required fields" });
        }

        const roleMap = {
            "adulto_mayor": "elder",
            "familiar": "relative",
            "voluntario": "volunteer"
        };
        role = roleMap[role] || role;

        if (!["elder", "relative", "volunteer"].includes(role)) {
            console.warn("Rol inválido recibido:", role);
            return res.status(400).json({ error: "Invalid role" });
        }

        const hash = await bcrypt.hash(password, 10);
        console.log("Hash generado correctamente");

        const result = await pool.query(
            `INSERT INTO users (national_id, full_name, phone, role, password_hash, email)
             VALUES ($1, $2, $3, $4, $5, $6)
             RETURNING id, full_name, role, email, created_at`,
            [national_id, full_name, phone, role, hash, email]
        );

        console.log("Usuario insertado:", result.rows[0]);

        res.status(201).json({
            message: "User registered successfully",
            user: result.rows[0]
        });
    } catch (error) {
        console.error("Error creating user:", error);

        if (error.code === "23505") {
            return res.status(409).json({ error: "National ID or email already exists" });
        }

        res.status(500).json({ error: "Error creating user" });
    }
};

export const updateUser = async (req, res) => {
    const { id } = req.params;
    const { full_name, phone, role, password, email } = req.body;

    try {
        let query = "UPDATE users SET full_name = $1, phone = $2, role = $3, email = $4";
        const params = [full_name, phone, role, email];

        if (password) {
            const hash = await bcrypt.hash(password, 10);
            query += ", password_hash = $" + (params.length + 1);
            params.push(hash);
        }

        query += " WHERE id = $" + (params.length + 1) + " RETURNING id, full_name, phone, role, email";
        params.push(id);

        const result = await pool.query(query, params);

        if (result.rows.length === 0) {
            return res.status(404).json({ error: "User not found" });
        }

        console.log("Usuario actualizado:", result.rows[0]);
        res.json(result.rows[0]);
    } catch (error) {
        console.error("Error updating user:", error);
        res.status(500).json({ error: "Error updating user" });
    }
};

export const deleteUser = async (req, res) => {
    const { id } = req.params;

    try {
        const result = await pool.query("DELETE FROM users WHERE id = $1 RETURNING *", [id]);
        if (result.rows.length === 0) {
            return res.status(404).json({ error: "User not found" });
        }

        console.log("Usuario eliminado:", result.rows[0]);
        res.json({ message: "User deleted successfully", user: result.rows[0] });
    } catch (error) {
        console.error("Error deleting user:", error);
        res.status(500).json({ error: "Error deleting user" });
    }
};

export const getUserByNationalId = async (req, res) => {
    const { national_id } = req.params;
    try {
        const result = await pool.query(
            "SELECT id, national_id, full_name, phone, role, email FROM users WHERE national_id = $1",
            [national_id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({ error: "User not found" });
        }

        res.json(result.rows[0]);
    } catch (error) {
        console.error("Error fetching user:", error);
        res.status(500).json({ error: "Error fetching user" });
    }
};

export const saveFcmToken = async (req, res) => {
  try {
    const { user_id, fcm_token } = req.body;

    if (!user_id || !fcm_token) {
      return res.status(400).json({ error: "Missing user_id or fcm_token" });
    }

    await pool.query(
      `UPDATE users SET fcm_token = $1 WHERE id = $2`,
      [fcm_token, user_id]
    );

    res.json({ success: true });
  } catch (err) {
    console.error("Error saving FCM token:", err);
    res.status(500).json({ error: "Error saving FCM token" });
  }
};