import { sendEmail } from "../utils/mailer.js";
import { pool } from "../db/connection.js";
import bcrypt from "bcrypt";

// Guardado temporal de códigos
const recoveryCodes = {};

export const sendRecoveryCode = async (req, res) => {
  try {
    const { email } = req.body;

    if (!email) {
      return res.status(400).json({ error: "Email requerido" });
    }

    const code = Math.floor(100000 + Math.random() * 900000).toString();

    recoveryCodes[email] = {
      code,
      expires: Date.now() + 10 * 60 * 1000 // 10 min
    };

    await sendEmail({
      to: email,
      subject: "Código de recuperación",
      text: `Tu código es: ${code}`,
    });

    res.json({ message: "Código enviado" });
  } catch (error) {
    console.error("ERROR enviando código:", error);
    res.status(500).json({ error: "Error enviando el correo" });
  }
};

export const verifyRecoveryCode = async (req, res) => {
  try {
    const { email, code } = req.body;

    if (!email || !code)
      return res.status(400).json({ error: "Email y código requeridos" });

    const record = recoveryCodes[email];

    if (!record)
      return res.status(400).json({ error: "No hay código generado para este correo" });

    if (Date.now() > record.expires)
      return res.status(400).json({ error: "Código expirado" });

    if (record.code !== code)
      return res.status(400).json({ error: "Código incorrecto" });

    res.json({ message: "Código verificado" });
  } catch (error) {
    console.error("ERROR verificando código:", error);
    res.status(500).json({ error: "Error verificando código" });
  }
};

export const resetPassword = async (req, res) => {
  try {
    const { email, newPassword } = req.body;

    if (!email || !newPassword)
      return res.status(400).json({ error: "Email y nueva contraseña requeridos" });

    const userCheck = await pool.query(
      "SELECT id FROM users WHERE email=$1",
      [email]
    );

    if (userCheck.rows.length === 0) {
      return res.status(404).json({ error: "Usuario no encontrado" });
    }

    const hashed = await bcrypt.hash(newPassword, 10);

    await pool.query(
      "UPDATE users SET password_hash=$1 WHERE email=$2",
      [hashed, email]
    );

    res.json({ message: "Contraseña actualizada" });
  } catch (error) {
    console.error("ERROR reseteando contraseña:", error);
    res.status(500).json({ error: "Error reseteando contraseña" });
  }
};
