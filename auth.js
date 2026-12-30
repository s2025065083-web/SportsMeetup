import { initializeApp, getApps } from "https://www.gstatic.com/firebasejs/13.5.1/firebase-app.js";
import {
  getAuth,
  onAuthStateChanged,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  signOut
} from "https://www.gstatic.com/firebasejs/13.5.1/firebase-auth.js";
import {
  getFirestore,
  doc,
  getDoc,
  setDoc,
  addDoc,
  collection,
  serverTimestamp
} from "https://www.gstatic.com/firebasejs/13.5.1/firebase-firestore.js";

// Replace with your full Firebase web app config from Project Settings
export const firebaseConfig = {
  projectId: "sportsmeetup-b3991"
};

const app = getApps().length ? getApps()[0] : initializeApp(firebaseConfig);
export const auth = getAuth(app);
export const db = getFirestore(app);

export async function registerUser({ name, email, password, role = "User" }) {
  const cred = await createUserWithEmailAndPassword(auth, email, password);
  const profile = {
    name: name.trim(),
    email: email.trim().toLowerCase(),
    role,
    createdAt: serverTimestamp()
  };
  await setDoc(doc(db, "users", cred.user.uid), profile);
  await logLoginActivity(cred.user, role, "register");
  return { user: cred.user, profile };
}

export async function loginUser({ email, password }) {
  const cred = await signInWithEmailAndPassword(auth, email, password);
  const profile = await getUserProfile(cred.user.uid);
  await logLoginActivity(cred.user, profile?.role || "User", "login");
  return { user: cred.user, profile };
}

export async function logoutUser() {
  await signOut(auth);
}

export async function getUserProfile(uid) {
  const snap = await getDoc(doc(db, "users", uid));
  return snap.exists() ? snap.data() : null;
}

export async function logLoginActivity(user, role, action = "login") {
  try {
    await addDoc(collection(db, "login_activity"), {
      uid: user.uid,
      email: user.email,
      role,
      action,
      timestamp: serverTimestamp()
    });
  } catch (err) {
    console.warn("Could not log login_activity:", err);
  }
}

export function watchAuth(callback) {
  return onAuthStateChanged(auth, async (user) => {
    if (!user) {
      callback(null, null);
      return;
    }
    const profile = await getUserProfile(user.uid);
    callback(user, profile);
  });
}
