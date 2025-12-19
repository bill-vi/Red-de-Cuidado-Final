import dotenv from "dotenv";
import notificationsRoutes from "./routes/notifications.js";

dotenv.config();

import express from "express";
import cors from "cors";

import usersRoutes from "./routes/users.js";
import alertsRoutes from "./routes/alerts.js";
import authRouter from "./routes/auth.js";
import relationsRoutes from "./routes/relations.js";
import recoveryRoutes from "./routes/recovery.js";
import deviceRoutes from "./routes/devices.js";

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
  res.send("API Red de Cuidado funcionando");
});

app.use("/api/users", usersRoutes);
app.use("/api/alerts", alertsRoutes);
app.use("/api/auth", authRouter);
app.use("/api/relations", relationsRoutes);
app.use("/api/recovery", recoveryRoutes);
app.use("/api/notifications", notificationsRoutes);
app.use("/api/devices", deviceRoutes);


const PORT = process.env.PORT || 3000;
app.listen(PORT, "0.0.0.0", () => {
  console.log(`Servidor escuchando en puerto ${PORT}`);
});

