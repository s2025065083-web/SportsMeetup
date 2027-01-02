import { createClient } from "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm";

const SUPABASE_URL = "https://ykqllzjdqorjgfgclhrs.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_k00FDWnGkijT_kA_rBZHog_1DXTMBAo";

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

export async function registerUser({ name, email, password, role = "User" }) {
  const { data, error } = await supabase.auth.signUp({
    email: email.trim().toLowerCase(),
    password,
    options: {
      data: { name: name.trim(), role }
    }
  });
  if (error) throw error;

  const user = data.user;
  const profile = {
    id: user.id,
    name: name.trim(),
    email: email.trim().toLowerCase(),
    role
  };

  // Store profile in your public.users table
  await supabase.from("users").upsert(profile);
  await logLoginActivity(user, role, "register");

  return { user, profile };
}

export async function loginUser({ email, password }) {
  const { data, error } = await supabase.auth.signInWithPassword({
    email: email.trim().toLowerCase(),
    password
  });
  if (error) throw error;

  const profile = await getUserProfile(data.user.id);
  await logLoginActivity(data.user, profile?.role || "User", "login");

  return { user: data.user, profile };
}

export async function logoutUser() {
  const { error } = await supabase.auth.signOut();
  if (error) throw error;
}

export async function getUserProfile(uid) {
  const { data, error } = await supabase
    .from("users")
    .select("*")
    .eq("id", uid)
    .maybeSingle();
  if (error) {
    console.warn("Could not fetch profile:", error.message);
    return null;
  }
  return data;
}

export async function logLoginActivity(user, role, action = "login") {
  const { error } = await supabase.from("login_activity").insert({
    uid: user.id,
    email: user.email,
    role,
    action
  });
  if (error) console.warn("Could not log login_activity:", error.message);
}

export function watchAuth(callback) {
  supabase.auth.getUser().then(async ({ data }) => {
    if (!data?.user) return callback(null, null);
    const profile = await getUserProfile(data.user.id);
    callback(data.user, profile);
  });

  const { data: listener } = supabase.auth.onAuthStateChange(async (_event, session) => {
    if (!session?.user) return callback(null, null);
    const profile = await getUserProfile(session.user.id);
    callback(session.user, profile);
  });

  return () => listener.subscription.unsubscribe();

  export async function requireRole(allowedRoles, redirectTo = "index.html") {
  const roles = Array.isArray(allowedRoles) ? allowedRoles : [allowedRoles];
  const { data, error } = await supabase.auth.getUser();
  const user = data?.user;

  if (error || !user) {
    window.location.replace(redirectTo);
    return null;
  }

  const profile = await getUserProfile(user.id);
  const role = profile?.role || user.user_metadata?.role || "User";

  if (!roles.includes(role)) {
    window.location.replace(redirectTo);
    return null;
  }

  return { user, profile: { ...profile, role } };
}
}
