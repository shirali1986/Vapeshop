// ======================================================================
// VapeForge — DATALAGER (store.js)
// ======================================================================
// Den här filen sköter all data som admin-sidan (admin.html) kan ändra:
// produkter, butiksinställningar (namn/slogan/färger) och fiktiva
// beställningar. Både butikssidan (index.html) och admin-sidan (admin.html)
// laddar in den här filen.
//
// ALLT SPARAS I WEBBLÄSARENS "localStorage", VILKET BETYDER:
//   - Ändringar du gör i admin finns kvar när du laddar om sidan, eller
//     stänger och öppnar webbläsaren igen — SÅ LÄNGE det är samma
//     webbläsare på samma dator.
//   - En annan besökare (eller du i en annan webbläsare/dator) ser INTE
//     dina ändringar, utan standardvärdena från products.js.
//   - Vill du att en ändring ska gälla "permanent" för alla som öppnar
//     filerna, redigera istället direkt i products.js.
//   - Admin-sidan har en "Återställ till standard"-knapp som raderar
//     dina localStorage-ändringar och går tillbaka till products.js.
//
// Du behöver INTE ändra något här för att använda admin-sidan — den
// här filen är appens "motor", inte något du redigerar för hand.
// ======================================================================

const STORAGE_KEYS = {
  products: "vapeforge_products",
  settings: "vapeforge_settings",
  orders: "vapeforge_orders",
  reviews: "vapeforge_reviews", // besökarrecensioner, se längst ner i filen
};

// Standardinställningar — används tills någon sparar egna i admin.
const DEFAULT_SETTINGS = {
  shopName: "VapeForge",
  tagline: "Kvalitet du kan lita på, smaker du inte glömmer.",
  accent: "#ff5fa2",
  accent2: "#5fd4ff",
};

function readJSON(key, fallback) {
  try {
    const raw = localStorage.getItem(key);
    if (!raw) return fallback;
    return JSON.parse(raw);
  } catch (e) {
    return fallback;
  }
}

function writeJSON(key, value) {
  try {
    localStorage.setItem(key, JSON.stringify(value));
    return true;
  } catch (e) {
    // localStorage kan vara avstängt (t.ex. privat läge) — appen funkar
    // ändå, men inget sparas mellan sidladdningar.
    console.warn("Kunde inte spara till localStorage:", e);
    return false;
  }
}

const Store = {
  // ---------------- PRODUKTER ----------------
  getProducts() {
    // PRODUCTS kommer från products.js, som måste laddas FÖRE den här filen.
    return readJSON(STORAGE_KEYS.products, PRODUCTS);
  },
  saveProducts(products) {
    writeJSON(STORAGE_KEYS.products, products);
  },
  resetProducts() {
    localStorage.removeItem(STORAGE_KEYS.products);
  },
  nextProductId(products) {
    return products.reduce((max, p) => Math.max(max, p.id), 0) + 1;
  },

  // ---------------- INSTÄLLNINGAR ----------------
  getSettings() {
    return { ...DEFAULT_SETTINGS, ...readJSON(STORAGE_KEYS.settings, {}) };
  },
  saveSettings(settings) {
    writeJSON(STORAGE_KEYS.settings, settings);
  },
  resetSettings() {
    localStorage.removeItem(STORAGE_KEYS.settings);
  },

  // ---------------- BESTÄLLNINGAR (fiktiva, skapas av kassaflödet) ----------------
  getOrders() {
    return readJSON(STORAGE_KEYS.orders, []);
  },
  addOrder(order) {
    const orders = Store.getOrders();
    orders.unshift(order); // nyaste först
    writeJSON(STORAGE_KEYS.orders, orders);
  },
  clearOrders() {
    localStorage.removeItem(STORAGE_KEYS.orders);
  },

  // ---------------- RECENSIONER FRÅN BESÖKARE ----------------
  // Sparas som { "<produkt-id>": [ { name, rating, text, date }, ... ] }.
  // Det här är separat från det fasta "rating"/"reviewCount"-fältet i
  // products.js (som du styr manuellt) — de här är recensioner besökare
  // skriver själva på produktsidan.
  getReviews(productId) {
    const all = readJSON(STORAGE_KEYS.reviews, {});
    return all[productId] || [];
  },
  addReview(productId, review) {
    const all = readJSON(STORAGE_KEYS.reviews, {});
    const list = all[productId] || [];
    list.unshift(review); // nyaste först
    all[productId] = list;
    writeJSON(STORAGE_KEYS.reviews, all);
  },
  deleteReview(productId, index) {
    const all = readJSON(STORAGE_KEYS.reviews, {});
    const list = all[productId] || [];
    list.splice(index, 1);
    all[productId] = list;
    writeJSON(STORAGE_KEYS.reviews, all);
  },
  getAllReviewsMap() {
    // { "<produkt-id>": [ { name, rating, text, date }, ... ] } för ALLA produkter.
    // Används av admin-sidans "Recensioner"-flik.
    return readJSON(STORAGE_KEYS.reviews, {});
  },
};
