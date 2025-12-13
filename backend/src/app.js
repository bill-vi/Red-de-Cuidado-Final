import express from "express";
import cors from "cors";
import dotenv from "dotenv";

import usersRoutes from "./routes/users.js";
import alertsRoutes from "./routes/alerts.js";
import authRouter from "./routes/auth.js";
import relationsRoutes from "./routes/relations.js";
import recoveryRoutes from "./routes/recovery.js";

dotenv.config();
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

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Servidor escuchando en puerto ${PORT}`);
});
