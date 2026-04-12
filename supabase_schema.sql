-- ============================================================
-- MAISON NOVA — Schéma Supabase complet
-- Coller dans : Supabase > SQL Editor > New Query > Run
-- ============================================================

-- ── 1. TABLE PRODUCTS ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS products (
  id            TEXT PRIMARY KEY,          -- ex: P001
  name          TEXT NOT NULL,
  img           TEXT,
  price         INTEGER NOT NULL DEFAULT 0,
  original_price INTEGER DEFAULT 0,
  stock         INTEGER NOT NULL DEFAULT 0,
  category      TEXT,
  badge         TEXT DEFAULT '',
  description   TEXT DEFAULT '',
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── 2. TABLE CUSTOMERS (dénormalisé depuis orders) ───────────
CREATE TABLE IF NOT EXISTS customers (
  id            SERIAL PRIMARY KEY,
  name          TEXT NOT NULL,
  email         TEXT,
  phone         TEXT,
  address       TEXT
);

-- ── 3. TABLE ORDERS ──────────────────────────────────────────
CREATE TABLE IF NOT EXISTS orders (
  id            TEXT PRIMARY KEY,          -- ex: ORD-2026-001
  customer_id   INTEGER REFERENCES customers(id),
  total         INTEGER NOT NULL DEFAULT 0,
  payment       TEXT DEFAULT 'card',       -- card|cod|paypal|virement
  pay_status    TEXT DEFAULT 'pending',    -- paid|pending|refunded|failed
  status        TEXT DEFAULT 'pending',    -- pending|confirmed|shipped|delivered|cancelled
  date          DATE DEFAULT CURRENT_DATE,
  tracking      TEXT,
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── 4. TABLE ORDER_ITEMS ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS order_items (
  id            SERIAL PRIMARY KEY,
  order_id      TEXT REFERENCES orders(id) ON DELETE CASCADE,
  product_id    TEXT REFERENCES products(id),
  qty           INTEGER NOT NULL DEFAULT 1,
  unit_price    INTEGER DEFAULT 0
);

-- ── 5. TABLE DELIVERIES ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS deliveries (
  tracking      TEXT PRIMARY KEY,          -- ex: TRK-MA-001
  order_id      TEXT REFERENCES orders(id),
  customer_name TEXT,
  city          TEXT,
  carrier       TEXT,                      -- Amana Express|Chronopost|DHL
  status        TEXT DEFAULT 'pending',    -- pending|shipped|delivered|returned
  eta           DATE,
  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── 6. TABLE SETTINGS ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS settings (
  key           TEXT PRIMARY KEY,
  value         TEXT NOT NULL,
  updated_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ── 7. TABLE AI_LOGS (historique agent Ollama) ───────────────
CREATE TABLE IF NOT EXISTS ai_logs (
  id            SERIAL PRIMARY KEY,
  action        TEXT NOT NULL,            -- stock_alert|description_gen|report
  input         TEXT,
  output        TEXT,
  created_at    TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- INDEX
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_orders_status    ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_pay_status ON orders(pay_status);
CREATE INDEX IF NOT EXISTS idx_products_stock   ON products(stock);
CREATE INDEX IF NOT EXISTS idx_deliveries_status ON deliveries(status);

-- ============================================================
-- AUTO-UPDATE updated_at via trigger
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_products_updated   BEFORE UPDATE ON products   FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_orders_updated     BEFORE UPDATE ON orders     FOR EACH ROW EXECUTE FUNCTION update_updated_at();
CREATE TRIGGER trg_deliveries_updated BEFORE UPDATE ON deliveries FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================
ALTER TABLE products   ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders     ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers  ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE settings   ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_logs    ENABLE ROW LEVEL SECURITY;

-- Politique : accès total pour les utilisateurs authentifiés (admin)
CREATE POLICY "admin_all_products"   ON products   FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "admin_all_orders"     ON orders     FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "admin_all_customers"  ON customers  FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "admin_all_items"      ON order_items FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "admin_all_deliveries" ON deliveries FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "admin_all_settings"   ON settings   FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "admin_all_ai_logs"    ON ai_logs    FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ============================================================
-- DONNÉES INITIALES — Settings
-- ============================================================
INSERT INTO settings (key, value) VALUES
  ('webhook_url',    'https://your-n8n.domain.com/webhook/orderflow/new'),
  ('currency',       'MAD'),
  ('stock_threshold','5'),
  ('email_notif',    'admin@maisonova.ma'),
  ('shipping_fee',   '0')
ON CONFLICT (key) DO NOTHING;

-- ============================================================
-- DONNÉES INITIALES — Products (vos 12 produits existants)
-- ============================================================
INSERT INTO products (id, name, img, price, original_price, stock, category, badge, description) VALUES
  ('P001','Vase Argile Brute','https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=80&h=80&fit=crop',380,480,8,'Décoration','Artisanal','Vase artisanal en argile brute.'),
  ('P002','Coussin Berbère','https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=80&h=80&fit=crop',290,350,15,'Textile','','Coussin traditionnel berbère.'),
  ('P003','Bougie Ambre & Oud','https://images.unsplash.com/photo-1603006905003-be475563bc59?w=80&h=80&fit=crop',160,220,3,'Bien-être','Bestseller','Bougie parfumée ambre et oud.'),
  ('P004','Plateau Laiton Martelé','https://images.unsplash.com/photo-1615800001964-5e4c80a8a2b8?w=80&h=80&fit=crop',520,680,5,'Artisanat','Nouveau','Plateau en laiton martelé.'),
  ('P005','Panier Osier Naturel','https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=80&h=80&fit=crop',220,280,12,'Décoration','','Panier en osier naturel.'),
  ('P006','Carafe Verre Soufflé','https://images.unsplash.com/photo-1544145945-f90425340c7e?w=80&h=80&fit=crop',340,420,0,'Artisanat','','Carafe en verre soufflé.'),
  ('P007','Tapis Kilim Mini','https://images.unsplash.com/photo-1600166898405-da9535204843?w=80&h=80&fit=crop',890,1200,4,'Textile','Édition limitée','Tapis kilim tissé à la main.'),
  ('P008','Diffuseur Céramique','https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?w=80&h=80&fit=crop',195,250,20,'Bien-être','','Diffuseur céramique.'),
  ('P009','Théière Traditionnelle','https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=80&h=80&fit=crop',450,550,10,'Cuisine','Populaire','Théière en cuivre.'),
  ('P010','Miroir Doré','https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=80&h=80&fit=crop',650,850,6,'Décoration','Luxueux','Miroir cadre doré.'),
  ('P011','Set de Cuisine','https://images.unsplash.com/photo-1603006905003-be475563bc59?w=80&h=80&fit=crop',320,400,15,'Cuisine','Éco','Set cuisine en inox.'),
  ('P012','Lampe de Table','https://images.unsplash.com/photo-1615800001964-5e4c80a8a2b8?w=80&h=80&fit=crop',280,360,8,'Décoration','','Lampe bois recyclé.')
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- REALTIME — activer pour ces tables
-- ============================================================
-- Dans Supabase > Database > Replication, activer :
-- products, orders, deliveries, ai_logs
-- OU via SQL :
ALTER PUBLICATION supabase_realtime ADD TABLE products;
ALTER PUBLICATION supabase_realtime ADD TABLE orders;
ALTER PUBLICATION supabase_realtime ADD TABLE deliveries;
ALTER PUBLICATION supabase_realtime ADD TABLE ai_logs;
