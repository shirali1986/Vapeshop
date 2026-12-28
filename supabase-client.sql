// ======================================================================
// VapeForge — SUPABASE-KLIENT (supabase-client.js)
// ======================================================================
const SUPABASE_URL = "https://lckxhjqutpargvygjmqs.supabase.co";
const SUPABASE_ANON_KEY = "sb_publishable_s17_7a1R19Wu8zl56iyVhg_6cAz8sVO";

const supabaseClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

const DEFAULT_SETTINGS = {
  shopName: "VapeForge",
  tagline: "Kvalitet du kan lita på, smaker du inte glömmer.",
  accent: "#ff5fa2",
  accent2: "#5fd4ff",
};

function rowToProduct(row) {
  return {
    id: row.id,
    category: row.category,
    brand: row.brand,
    name: row.name,
    tagline: row.tagline,
    description: row.description,
    volumeMl: row.volume_ml,
    nicotineMg: row.nicotine_mg,
    price: row.price,
    badge: row.badge || "",
    gradientFrom: row.gradient_from,
    gradientTo: row.gradient_to,
    rating: row.rating,
    reviewCount: row.review_count,
    inStock: row.in_stock,
  };
}

function productToRow(p) {
  return {
    id: p.id,
    category: p.category,
    brand: p.brand,
    name: p.name,
    tagline: p.tagline,
    description: p.description,
    volume_ml: p.volumeMl,
    nicotine_mg: p.nicotineMg,
    price: p.price,
    badge: p.badge,
    gradient_from: p.gradientFrom,
    gradient_to: p.gradientTo,
    rating: p.rating,
    review_count: p.reviewCount,
    in_stock: p.inStock,
  };
}

function rowToSettings(row) {
  return {
    shopName: row.shop_name,
    tagline: row.tagline,
    accent: row.accent,
    accent2: row.accent2,
  };
}

function settingsToRow(s) {
  return {
    id: 1,
    shop_name: s.shopName,
    tagline: s.tagline,
    accent: s.accent,
    accent2: s.accent2,
  };
}

function rowToOrder(row) {
  return {
    id: row.id,
    date: row.created_at,
    items: row.items,
    subtotal: row.subtotal,
    shipping: row.shipping,
    total: row.total,
  };
}

function rowToReview(row) {
  return {
    id: row.id,
    productId: row.product_id,
    name: row.name,
    rating: row.rating,
    text: row.text,
    date: row.created_at,
  };
}

const Backend = {
  async getProducts() {
    const { data, error } = await supabaseClient.from("products").select("*").order("id");
    if (error) {
      console.error("Kunde inte hämta produkter:", error);
      return [];
    }
    return data.map(rowToProduct);
  },

  async addProduct(product) {
    const { error } = await supabaseClient.from("products").insert(productToRow(product));
    if (error) console.error("Kunde inte lägga till produkt:", error);
    return !error;
  },

  async updateProduct(product) {
    const { id, ...rest } = productToRow(product);
    const { error } = await supabaseClient.from("products").update(rest).eq("id", id);
    if (error) console.error("Kunde inte uppdatera produkt:", error);
    return !error;
  },

  async deleteProduct(id) {
    const { error } = await supabaseClient.from("products").delete().eq("id", id);
    if (error) console.error("Kunde inte ta bort produkt:", error);
    return !error;
  },

  async getSettings() {
    const { data, error } = await supabaseClient.from("shop_settings").select("*").eq("id", 1).single();
    if (error || !data) {
      console.error("Kunde inte hämta inställningar:", error);
      return { shopName: "VapeForge", tagline: "", accent: "#ff5fa2", accent2: "#5fd4ff" };
    }
    return rowToSettings(data);
  },

  async saveSettings(settings) {
    const { error } = await supabaseClient.from("shop_settings").upsert(settingsToRow(settings));
    if (error) console.error("Kunde inte spara inställningar:", error);
    return !error;
  },

  async resetSettings() {
    return Backend.saveSettings(DEFAULT_SETTINGS);
  },

  async getOrders() {
    const { data, error } = await supabaseClient
      .from("orders")
      .select("*")
      .order("created_at", { ascending: false });
    if (error) {
      console.error("Kunde inte hämta beställningar:", error);
      return [];
    }
    return data.map(rowToOrder);
  },

  async addOrder(order) {
    const { data, error } = await supabaseClient
      .from("orders")
      .insert({ items: order.items, subtotal: order.subtotal, shipping: order.shipping, total: order.total })
      .select()
      .single();
    if (error) {
      console.error("Kunde inte spara beställning:", error);
      return null;
    }
    return rowToOrder(data);
  },

  async clearOrders() {
    const { error } = await supabaseClient.from("orders").delete().neq("id", -1);
    if (error) console.error("Kunde inte rensa beställningar:", error);
    return !error;
  },

  async getReviews(productId) {
    const { data, error } = await supabaseClient
      .from("reviews")
      .select("*")
      .eq("product_id", productId)
      .order("created_at", { ascending: false });
    if (error) {
      console.error("Kunde inte hämta recensioner:", error);
      return [];
    }
    return data.map(rowToReview);
  },

  async addReview(productId, review) {
    const { error } = await supabaseClient
      .from("reviews")
      .insert({ product_id: productId, name: review.name, rating: review.rating, text: review.text });
    if (error) console.error("Kunde inte spara recension:", error);
    return !error;
  },

  async deleteReview(reviewId) {
    const { error } = await supabaseClient.from("reviews").delete().eq("id", reviewId);
    if (error) console.error("Kunde inte ta bort recension:", error);
    return !error;
  },

  async getAllReviews() {
    const { data, error } = await supabaseClient
      .from("reviews")
      .select("*")
      .order("created_at", { ascending: false });
    if (error) {
      console.error("Kunde inte hämta recensioner:", error);
      return [];
    }
    return data.map(rowToReview);
  },
};
