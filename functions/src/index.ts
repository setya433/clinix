import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import { FieldValue } from "firebase-admin/firestore";

admin.initializeApp();

const db = admin.firestore();
const auth = admin.auth();


interface CreateDoctorData {
  name: string;
  email: string;
  specialty?: string;
  clinicId: string;
}

export const createDoctor = onCall(
  async (request) => {
    if (!request.auth) {
      throw new HttpsError(
        "unauthenticated",
        "User must be logged in"
      );
    }

    const ownerId = request.auth.uid;
    const data = request.data as CreateDoctorData;

    const {name, email, specialty, clinicId} = data;

    if (!name || !email || !clinicId) {
      throw new HttpsError(
        "invalid-argument",
        "Missing required fields"
      );
    }

    const ownerSnap = await db.doc(`users/${ownerId}`).get();

    if (!ownerSnap.exists) {
      throw new HttpsError(
        "permission-denied",
        "Owner not found"
      );
    }

    const ownerData = ownerSnap.data();

    if (ownerData?.role !== "owner") {
      throw new HttpsError(
        "permission-denied",
        "Only clinic owner can create doctor"
      );
    }

    if (ownerData.clinicId !== clinicId) {
      throw new HttpsError(
        "permission-denied",
        "Clinic mismatch"
      );
    }

    // =========================
    // CREATE AUTH USER
    // =========================
    let userRecord;

    try {
      userRecord = await auth.createUser({
        email,
        password: "doctor123",
        displayName: name,
      });
    } catch (error: unknown) {
      const err = error as { code?: string };

      if (err.code === "auth/email-already-exists") {
        throw new HttpsError(
          "already-exists",
          "Email already registered"
        );
      }

      throw new HttpsError(
        "internal",
        "Failed to create doctor"
      );
    }

    const doctorId = userRecord.uid;

    const batch = db.batch();

    batch.set(db.doc(`users/${doctorId}`), {
      role: "doctor",
      name,
      email,
      clinicId,
      createdAt: FieldValue.serverTimestamp(),
    });

    batch.set(db.doc(`clinics/${clinicId}/doctors/${doctorId}`), {
      name,
      specialty: specialty ?? "General",
      isActive: true,
      createdAt: FieldValue.serverTimestamp(),
    });

    try {
      await batch.commit();
    } catch (error) {
      await auth.deleteUser(doctorId);
      throw new HttpsError("internal", "Failed to save doctor data");
    }


    return {
      success: true,
      doctorId,
      tempPassword: "doctor123",
    };
  }
);
