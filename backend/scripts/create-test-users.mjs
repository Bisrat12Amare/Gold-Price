#!/usr/bin/env node
/**
 * Werq (ወርቅ) — Create local test users via Supabase Admin API
 * Usage: node scripts/create-test-users.mjs
 * Requires: SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY in .env
 */

import { createClient } from "@supabase/supabase-js";
import { config } from "dotenv";
import { fileURLToPath } from "url";
import { dirname, join } from "path";

const __dirname = dirname(fileURLToPath(import.meta.url));
config({ path: join(__dirname, "..", ".env") });

const supabaseUrl = process.env.SUPABASE_URL;
const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !serviceRoleKey) {
  console.error("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in .env");
  process.exit(1);
}

const admin = createClient(supabaseUrl, serviceRoleKey, {
  auth: { autoRefreshToken: false, persistSession: false },
});

const users = [
  {
    email: process.env.WERQ_ADMIN_EMAIL ?? "admin@werq.app",
    password: process.env.WERQ_ADMIN_PASSWORD ?? "WerqAdmin123!",
    fullName: "Werq Admin",
    role: "admin",
  },
  {
    email: process.env.WERQ_USER_EMAIL ?? "user@werq.app",
    password: process.env.WERQ_USER_PASSWORD ?? "WerqUser123!",
    fullName: "Test User",
    role: "user",
  },
];

async function upsertUser({ email, password, fullName, role }) {
  const { data: list } = await admin.auth.admin.listUsers();
  const existing = list?.users?.find((u) => u.email === email);

  let userId = existing?.id;

  if (!existing) {
    const { data, error } = await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { full_name: fullName },
    });
    if (error) throw error;
    userId = data.user.id;
    console.log(`Created user: ${email}`);
  } else {
    console.log(`User already exists: ${email}`);
  }

  if (role === "admin") {
    const { error } = await admin
      .from("profiles")
      .update({ role: "admin", full_name: fullName })
      .eq("id", userId);
    if (error) throw error;
    console.log(`Promoted to admin: ${email}`);
  }

  return userId;
}

async function main() {
  console.log("Creating Werq test users...\n");
  for (const u of users) {
    await upsertUser(u);
  }
  console.log("\nDone. Run `supabase db reset` or seed.sql to apply gold prices and announcements.");
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
