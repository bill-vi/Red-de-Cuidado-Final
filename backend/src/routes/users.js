import express from "express";
import {
    getUsers,
    createUser,
    getUserById,
    updateUser,
    deleteUser,
    getUserByNationalId,
    saveFcmToken
} from "../controllers/usersController.js";

const router = express.Router();

router.get("/", getUsers);
router.post("/", createUser);
router.get("/:id", getUserById);
router.put("/:id", updateUser);
router.delete("/:id", deleteUser);
router.get("/by-national-id/:national_id", getUserByNationalId);
router.post("/fcm-token", saveFcmToken);

export default router;
