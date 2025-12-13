// backend/src/utils/firebase.js
import admin from "firebase-admin";
import path from "path";
import fs from "fs";

// Ruta al JSON que descargaste
const serviceAccountPath = path.resolve("./src/utils/service-account.json");

// Leer el archivo JSON
const serviceAccount = JSON.parse(fs.readFileSync(serviceAccountPath, "utf-8"));

// Inicializar Firebase Admin
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

// Exportar el objeto de mensajería para usar en alertsController.js
export const fcm = admin.messaging();
