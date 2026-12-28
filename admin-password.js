// ======================================================================
// VapeForge — ADMIN-LÖSENORD (admin-password.js)
// ======================================================================
// Byt ut texten mellan citattecknen nedan mot ditt eget lösenord.
// Det är det du skriver in på admin.html för att komma in.
//
// VIKTIGT ATT FÖRSTÅ — LÄS DETTA:
//   Det här är ETT ENKELT HINDER, INTE RIKTIG SÄKERHET. Den här filen
//   skickas till och läses av vem som helsts webbläsare som öppnar
//   admin.html, så en tekniskt kunnig person kan läsa lösenordet direkt
//   i sidans källkod (högerklick → "Visa sidkälla"/"Inspect").
//   Dessutom tillåter databasen just nu skrivningar från vem som helst
//   som har den publika Supabase-nyckeln (se supabase_schema_update.sql),
//   vilket betyder att någon i teorin skulle kunna ändra data direkt mot
//   Supabase, helt utan att gå via admin.html eller detta lösenord.
//
//   Lösenordet här stoppar alltså vanliga, nyfikna besökare från att
//   klicka sig in på admin-sidan — men skyddar inte mot någon som
//   verkligen vill ta sig förbi. Vill du ha RIKTIG säkerhet (inloggning
//   kopplad till Supabase som faktiskt låser databasen bakom ett
//   lösenord), säg till så bygger jag det istället.
// ======================================================================

const ADMIN_PASSWORD = "Khankhan1986"; // <-- ÄNDRA DETTA TILL DITT EGET LÖSENORD
