/**
 * NurtureAI Firebase Cloud Functions
 * Phone Number + Password Authentication
 *
 * Architecture:
 * - `phone_accounts/{normalizedPhone}` Firestore collection (backend-only, locked by rules)
 *   stores: { uid, passwordHash, failedAttempts, lockUntil, createdAt, updatedAt }
 * - `users/{uid}` stores the public profile (no passwords)
 *
 * Endpoints (HTTPS Callable):
 *   registerWithPhoneAndPassword  — register new phone account
 *   loginWithPhoneAndPassword     — log in with phone + password → custom token
 */

import * as functions from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import * as bcrypt from "bcryptjs";

admin.initializeApp();
const db = admin.firestore();
const auth = admin.auth();

// ---------------------------------------------------------------------------
// Constants
// ---------------------------------------------------------------------------
const BCRYPT_ROUNDS = 12;
const MAX_FAILED_ATTEMPTS = 10;
const LOCKOUT_MINUTES = 15;
const MIN_PASSWORD_LENGTH = 8;

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/** Normalise any phone number into E.164 format with Pakistan (+92) default. */
function normalizePhone(raw: string): string {
  // Strip all whitespace, dashes, parentheses
  let phone = raw.replace(/[\s\-().]/g, "");

  // Already in E.164?
  if (/^\+\d{7,15}$/.test(phone)) {
    return phone;
  }

  // Pakistani local formats: 0300... → +92300...
  if (/^0\d{9,10}$/.test(phone)) {
    return "+92" + phone.slice(1);
  }

  // Plain digits without country code — assume Pakistan
  if (/^\d{10}$/.test(phone)) {
    return "+92" + phone;
  }

  throw new functions.HttpsError(
    "invalid-argument",
    "Invalid phone number format. Use E.164 format such as +923001234567."
  );
}

/** Validate password strength. */
function validatePassword(password: string): void {
  if (typeof password !== "string" || password.length < MIN_PASSWORD_LENGTH) {
    throw new functions.HttpsError(
      "invalid-argument",
      `Password must be at least ${MIN_PASSWORD_LENGTH} characters long.`
    );
  }
}

/** Check whether the account is currently locked out. */
function checkLockout(
  failedAttempts: number,
  lockUntil: admin.firestore.Timestamp | null
): void {
  if (failedAttempts >= MAX_FAILED_ATTEMPTS) {
    const now = admin.firestore.Timestamp.now();
    if (lockUntil && lockUntil.toMillis() > now.toMillis()) {
      const minutesLeft = Math.ceil(
        (lockUntil.toMillis() - now.toMillis()) / 60000
      );
      throw new functions.HttpsError(
        "resource-exhausted",
        `Too many failed attempts. Account locked for ${minutesLeft} more minute(s). Please try again later.`
      );
    }
  }
}

// ---------------------------------------------------------------------------
// 1. registerWithPhoneAndPassword
// ---------------------------------------------------------------------------
export const registerWithPhoneAndPassword = functions.onCall(
  { region: "us-central1", enforceAppCheck: false },
  async (request) => {
    const data = request.data as {
      phoneNumber?: string;
      password?: string;
      name?: string;
    };

    // --- Validate inputs ---
    if (!data.phoneNumber || typeof data.phoneNumber !== "string") {
      throw new functions.HttpsError("invalid-argument", "Phone number is required.");
    }
    if (!data.password || typeof data.password !== "string") {
      throw new functions.HttpsError("invalid-argument", "Password is required.");
    }
    if (!data.name || typeof data.name !== "string" || data.name.trim().length === 0) {
      throw new functions.HttpsError("invalid-argument", "Name is required.");
    }

    const normalizedPhone = normalizePhone(data.phoneNumber);
    validatePassword(data.password);
    const name = data.name.trim();

    // --- Check for duplicate registration (atomic) ---
    const phoneDocRef = db.collection("phone_accounts").doc(normalizedPhone);

    const result = await db.runTransaction(async (txn) => {
      const phoneSnap = await txn.get(phoneDocRef);

      if (phoneSnap.exists) {
        throw new functions.HttpsError(
          "already-exists",
          "An account with this phone number already exists. Please log in."
        );
      }

      // Hash password
      const passwordHash = await bcrypt.hash(data.password as string, BCRYPT_ROUNDS);

      // Create Firebase Auth user (phone numbers are stored as displayName metadata;
      // we use a synthetic email as internal identity anchor for Firebase Auth)
      let firebaseUser: admin.auth.UserRecord;
      try {
        firebaseUser = await auth.createUser({
          displayName: name,
          // phoneNumber is NOT set here because Firebase Phone Auth is a separate
          // provider. We manage phone identity in phone_accounts collection.
        });
      } catch (err: unknown) {
        const e = err as { code?: string; message?: string };
        throw new functions.HttpsError(
          "internal",
          `Failed to create Firebase user: ${e.message ?? "unknown error"}`
        );
      }

      const uid = firebaseUser.uid;
      const now = admin.firestore.Timestamp.now();

      // Write phone account credentials (backend-only collection)
      txn.set(phoneDocRef, {
        uid,
        passwordHash,
        failedAttempts: 0,
        lockUntil: null,
        createdAt: now,
        updatedAt: now,
      });

      // Write public user profile
      const userDocRef = db.collection("users").doc(uid);
      txn.set(userDocRef, {
        uid,
        name,
        email: null,
        phoneNumber: normalizedPhone,
        authMethod: "phone",
        createdAt: now,
        updatedAt: now,
      });

      return { uid };
    });

    // Issue custom token outside the transaction
    try {
      const customToken = await auth.createCustomToken(result.uid, {
        authMethod: "phone",
        phoneNumber: normalizedPhone,
      });
      return { customToken, uid: result.uid };
    } catch (err: unknown) {
      const e = err as { message?: string };
      throw new functions.HttpsError(
        "internal",
        `Failed to create custom token: ${e.message ?? "unknown error"}`
      );
    }
  }
);

// ---------------------------------------------------------------------------
// 2. loginWithPhoneAndPassword
// ---------------------------------------------------------------------------
export const loginWithPhoneAndPassword = functions.onCall(
  { region: "us-central1", enforceAppCheck: false },
  async (request) => {
    const data = request.data as {
      phoneNumber?: string;
      password?: string;
    };

    if (!data.phoneNumber || typeof data.phoneNumber !== "string") {
      throw new functions.HttpsError("invalid-argument", "Phone number is required.");
    }
    if (!data.password || typeof data.password !== "string") {
      throw new functions.HttpsError("invalid-argument", "Password is required.");
    }

    const normalizedPhone = normalizePhone(data.phoneNumber);

    const phoneDocRef = db.collection("phone_accounts").doc(normalizedPhone);
    const phoneSnap = await phoneDocRef.get();

    // Always use a generic message to prevent phone-number enumeration
    if (!phoneSnap.exists) {
      throw new functions.HttpsError(
        "unauthenticated",
        "Incorrect phone number or password. Please check your credentials."
      );
    }

    const accountData = phoneSnap.data() as {
      uid: string;
      passwordHash: string;
      failedAttempts: number;
      lockUntil: admin.firestore.Timestamp | null;
    };

    // Check lockout before verifying password
    checkLockout(accountData.failedAttempts, accountData.lockUntil);

    // Verify password
    const passwordMatch = await bcrypt.compare(
      data.password,
      accountData.passwordHash
    );

    if (!passwordMatch) {
      const newAttempts = accountData.failedAttempts + 1;
      const updateData: Record<string, unknown> = {
        failedAttempts: newAttempts,
        updatedAt: admin.firestore.Timestamp.now(),
      };

      if (newAttempts >= MAX_FAILED_ATTEMPTS) {
        // Lock account for LOCKOUT_MINUTES
        const lockUntil = new Date();
        lockUntil.setMinutes(lockUntil.getMinutes() + LOCKOUT_MINUTES);
        updateData.lockUntil = admin.firestore.Timestamp.fromDate(lockUntil);
      }

      await phoneDocRef.update(updateData);

      const remaining = MAX_FAILED_ATTEMPTS - newAttempts;
      if (remaining <= 0) {
        throw new functions.HttpsError(
          "resource-exhausted",
          `Too many failed attempts. Account locked for ${LOCKOUT_MINUTES} minutes.`
        );
      }

      throw new functions.HttpsError(
        "unauthenticated",
        "Incorrect phone number or password. Please check your credentials."
      );
    }

    // Success — reset failed attempts, issue token
    await phoneDocRef.update({
      failedAttempts: 0,
      lockUntil: null,
      updatedAt: admin.firestore.Timestamp.now(),
    });

    // Ensure user profile exists (recovery for edge cases)
    const userDocRef = db.collection("users").doc(accountData.uid);
    const userSnap = await userDocRef.get();
    if (!userSnap.exists) {
      await userDocRef.set({
        uid: accountData.uid,
        name: "Nurture Mom",
        email: null,
        phoneNumber: normalizedPhone,
        authMethod: "phone",
        createdAt: admin.firestore.Timestamp.now(),
        updatedAt: admin.firestore.Timestamp.now(),
      });
    } else {
      await userDocRef.update({ updatedAt: admin.firestore.Timestamp.now() });
    }

    try {
      const customToken = await auth.createCustomToken(accountData.uid, {
        authMethod: "phone",
        phoneNumber: normalizedPhone,
      });
      return { customToken, uid: accountData.uid };
    } catch (err: unknown) {
      const e = err as { message?: string };
      throw new functions.HttpsError(
        "internal",
        `Failed to create custom token: ${e.message ?? "unknown error"}`
      );
    }
  }
);

