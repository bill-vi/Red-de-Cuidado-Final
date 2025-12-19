import { fcm } from "../utils/firebase.js";

export const sendTestNotification = async (req, res) => {
  try {
    const { token } = req.body;

    if (!token) {
      return res.status(400).json({ error: "Token FCM requerido" });
    }

    const message = {
      token,
      notification: {
        title: "Prueba FCM ✅",
        body: "Esta notificación viene desde tu backend 🚀",
      },
      android: {
        priority: "high",
      },
    };

    const response = await fcm.send(message);

    res.json({
      success: true,
      firebaseResponse: response,
    });
  } catch (error) {
    console.error("Error FCM:", error);
    res.status(500).json({ error: error.message });
  }
};
