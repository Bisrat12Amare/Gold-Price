// Werq (ወርቅ) — Edge Function: Admin gold price update with validation
// Deploy: supabase functions deploy update-gold-price

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

interface UpdateGoldPriceRequest {
  id: string;
  buy_price: number;
  sell_price: number;
  notes?: string;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return jsonResponse({ error: "Missing Authorization header" }, 401);
    }

    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const {
      data: { user },
      error: userError,
    } = await supabase.auth.getUser();

    if (userError || !user) {
      return jsonResponse({ error: "Unauthorized" }, 401);
    }

    const { data: profile, error: profileError } = await supabase
      .from("profiles")
      .select("role, is_active")
      .eq("id", user.id)
      .single();

    if (profileError || !profile) {
      return jsonResponse({ error: "Profile not found" }, 403);
    }

    if (profile.role !== "admin" || profile.is_active !== true) {
      return jsonResponse({ error: "Admin access required" }, 403);
    }

    const body: UpdateGoldPriceRequest = await req.json();

    if (!body.id || body.buy_price == null || body.sell_price == null) {
      return jsonResponse(
        { error: "id, buy_price, and sell_price are required" },
        400,
      );
    }

    if (body.buy_price < 0 || body.sell_price < 0) {
      return jsonResponse({ error: "Prices must be non-negative" }, 400);
    }

    if (body.sell_price < body.buy_price) {
      return jsonResponse(
        { error: "sell_price must be greater than or equal to buy_price" },
        400,
      );
    }

    const { data, error } = await supabase
      .from("gold_prices")
      .update({
        buy_price: body.buy_price,
        sell_price: body.sell_price,
        notes: body.notes ?? null,
        updated_by: user.id,
      })
      .eq("id", body.id)
      .select()
      .single();

    if (error) {
      return jsonResponse({ error: error.message }, 400);
    }

    return jsonResponse({ success: true, data }, 200);
  } catch (err) {
    const message = err instanceof Error ? err.message : "Unknown error";
    return jsonResponse({ error: message }, 500);
  }
});

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
