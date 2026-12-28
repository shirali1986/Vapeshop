-- ======================================================================
-- VapeForge — Supabase-schema, DEL 2 (supabase_schema_update.sql)
-- ======================================================================
-- Du har redan kört "supabase_schema.sql" en gång (den som skapade
-- tabellerna products, shop_settings och orders). Den här filen lägger
-- till det som behövdes när butiken utökades med recensioner, och
-- öppnar upp lite mer åtkomst så att admin.html (som inte har någon
-- inloggning) faktiskt kan lägga till/ändra/ta bort saker.
--
-- SÅ HÄR GÖR DU: samma som förra gången — öppna SQL Editor i Supabase,
-- klistra in HELA den här filen, klicka Run.
-- Det är säkert att köra den flera gånger — den kraschar inte om något
-- redan finns, den hoppar bara över det.
-- ======================================================================

-- ----------------------------------------------------------------------
-- NY TABELL: reviews (recensioner som besökare skriver på produktsidan)
-- ----------------------------------------------------------------------
create table if not exists reviews (
  id         bigint generated always as identity primary key,
  product_id bigint not null references products(id) on delete cascade,
  name       text not null,
  rating     int not null check (rating between 1 and 5),
  text       text not null,
  created_at timestamptz not null default now()
);

alter table reviews enable row level security;

drop policy if exists "Alla kan läsa recensioner" on reviews;
create policy "Alla kan läsa recensioner"
  on reviews for select
  using (true);

drop policy if exists "Alla kan skriva recensioner" on reviews;
create policy "Alla kan skriva recensioner"
  on reviews for insert
  with check (true);

drop policy if exists "Alla kan ta bort recensioner" on reviews;
create policy "Alla kan ta bort recensioner"
  on reviews for delete
  using (true);

-- ----------------------------------------------------------------------
-- ÖPPNA UPP SKRIVÅTKOMST FÖR ADMIN-SIDAN
-- ----------------------------------------------------------------------
-- Första schemat tillät bara LÄSNING av produkter/inställningar för den
-- publika nyckeln ("anon"/"publishable"), eftersom tanken då var att
-- skrivningar skulle göras med en hemlig nyckel från en riktig backend.
--
-- Du har valt en admin-sida UTAN inloggning, som körs direkt i
-- webbläsaren med den publika nyckeln. För att "Lägg till produkt",
-- "Redigera", "Ta bort" och "Spara inställningar" ska fungera i
-- admin.html måste den publika nyckeln också få lov att skriva.
--
-- KONSEKVENS ATT KÄNNA TILL: det betyder att VEM SOM HELST som har
-- länken till admin.html (eller bara kan webbläsarens utvecklarverktyg
-- och din publika nyckel) kan ändra butiken. Det är samma öppenhet som
-- när allt bara låg i din egen webbläsares localStorage — bara att det
-- nu gäller för alla, inte bara dig. Vill du stänga det senare med ett
-- lösenord, säg bara till.
-- ----------------------------------------------------------------------

drop policy if exists "Alla kan lägga till produkter" on products;
create policy "Alla kan lägga till produkter"
  on products for insert
  with check (true);

drop policy if exists "Alla kan uppdatera produkter" on products;
create policy "Alla kan uppdatera produkter"
  on products for update
  using (true)
  with check (true);

drop policy if exists "Alla kan ta bort produkter" on products;
create policy "Alla kan ta bort produkter"
  on products for delete
  using (true);

drop policy if exists "Alla kan uppdatera butiksinställningar" on shop_settings;
create policy "Alla kan uppdatera butiksinställningar"
  on shop_settings for update
  using (true)
  with check (true);

-- Admin-sidans "Beställningar"-flik behöver kunna LÄSA beställningar,
-- vilket det första schemat medvetet inte tillät (då fanns ingen
-- admin-sida kopplad till Supabase än). Samma öppenhet-resonemang som
-- ovan gäller här.
drop policy if exists "Alla kan läsa beställningar" on orders;
create policy "Alla kan läsa beställningar"
  on orders for select
  using (true);
