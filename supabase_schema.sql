-- ====================================================================
-- MEDIOCARE PRO: ENTERPRISE WHOLESALE PHARMACY MANAGEMENT SCHEMA (Vastage Systems)
-- Full Sage ERP Replacement with Multi-Branch, Batch Expiry Tracking, HR Payroll, B2B Debtors & Petty Cash
-- ====================================================================

-- 1. BRANCHES TABLE
CREATE TABLE IF NOT EXISTS branches (
    branch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    location TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. USERS TABLE (PIN Auth, HR Payroll & M-Pesa Phone)
CREATE TABLE IF NOT EXISTS users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID REFERENCES branches(branch_id) ON DELETE SET NULL,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('ceo', 'storekeeper', 'cashier')),
    pin_code VARCHAR(4) NOT NULL,
    base_salary NUMERIC(12, 2) DEFAULT 45000.00,
    commission_rate NUMERIC(5, 4) DEFAULT 0.02,
    mpesa_phone TEXT DEFAULT '+254712345678',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. INVENTORY TABLE
CREATE TABLE IF NOT EXISTS inventory (
    item_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    total_stock INT NOT NULL DEFAULT 0,
    unit_price NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    low_stock_threshold INT NOT NULL DEFAULT 1500,
    batch_number TEXT DEFAULT 'BAT-GEN-2026',
    manufacture_date DATE DEFAULT CURRENT_DATE - INTERVAL '6 months',
    expiry_date DATE DEFAULT CURRENT_DATE + INTERVAL '1 year',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. INVENTORY BATCHES TABLE (FEFO Audit & Expiry Risk)
CREATE TABLE IF NOT EXISTS inventory_batches (
    batch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    item_id UUID REFERENCES inventory(item_id) ON DELETE CASCADE,
    batch_number TEXT NOT NULL,
    expiry_date DATE NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. BRANCH STOCK TABLE
CREATE TABLE IF NOT EXISTS branch_stock (
    branch_id UUID REFERENCES branches(branch_id) ON DELETE CASCADE,
    item_id UUID REFERENCES inventory(item_id) ON DELETE CASCADE,
    quantity INT NOT NULL DEFAULT 0,
    PRIMARY KEY (branch_id, item_id)
);

-- 6. TRANSACTIONS TABLE (POS & Wholesale Auto-Discounts)
CREATE TABLE IF NOT EXISTS transactions (
    transaction_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID REFERENCES branches(branch_id) ON DELETE CASCADE,
    amount NUMERIC(12, 2) NOT NULL,
    discount_percentage NUMERIC(5, 2) DEFAULT 0.00,
    mpesa_receipt TEXT UNIQUE NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('COMPLETED', 'SETTLED', 'CANCELLED')),
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- 7. LOGISTICS DISPATCH TABLE (Storekeeper Lorry Receiver)
CREATE TABLE IF NOT EXISTS logistics (
    dispatch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_name TEXT NOT NULL,
    branch_destination UUID REFERENCES branches(branch_id) ON DELETE CASCADE,
    item_payload JSONB NOT NULL,
    expected_qty INT NOT NULL,
    received_qty INT NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('in-transit', 'received')),
    variance_alert BOOLEAN DEFAULT FALSE,
    notes TEXT,
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- 8. HR & PAYROLL RECORDS TABLE (Sage Replacement)
CREATE TABLE IF NOT EXISTS payroll_records (
    payroll_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
    month_year TEXT NOT NULL,
    base_pay NUMERIC(12, 2) NOT NULL,
    commissions_earned NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    variance_deductions NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_pay NUMERIC(12, 2) NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('pending', 'paid')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 9. B2B CREDIT DEBTORS TABLE (Clinic Accounts & Debt Collection)
CREATE TABLE IF NOT EXISTS b2b_debtors (
    debtor_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    clinic_name TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    total_owed NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    due_date DATE NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('active', 'overdue')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 10. SMART PROCUREMENT PURCHASE ORDERS TABLE
CREATE TABLE IF NOT EXISTS purchase_orders (
    po_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_name TEXT NOT NULL,
    item_id UUID REFERENCES inventory(item_id) ON DELETE CASCADE,
    suggested_qty INT NOT NULL DEFAULT 1000,
    status TEXT NOT NULL CHECK (status IN ('draft', 'ordered')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 11. PETTY CASH BRANCH EXPENSES TABLE
CREATE TABLE IF NOT EXISTS branch_expenses (
    expense_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID REFERENCES branches(branch_id) ON DELETE CASCADE,
    amount NUMERIC(10, 2) NOT NULL,
    category TEXT NOT NULL CHECK (category IN ('fuel', 'cleaning', 'misc')),
    logged_by UUID REFERENCES users(user_id) ON DELETE CASCADE,
    notes TEXT,
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- ====================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ====================================================================
ALTER TABLE branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE branch_stock ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE logistics ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE b2b_debtors ENABLE ROW LEVEL SECURITY;
ALTER TABLE purchase_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE branch_expenses ENABLE ROW LEVEL SECURITY;

-- CEO Has Full Access Across All Tables
CREATE POLICY ceo_full_access ON branches FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_users ON users FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_inventory ON inventory FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_batches ON inventory_batches FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_transactions ON transactions FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_logistics ON logistics FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_payroll ON payroll_records FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_debtors ON b2b_debtors FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_po ON purchase_orders FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');
CREATE POLICY ceo_full_expenses ON branch_expenses FOR ALL USING (auth.jwt() ->> 'role' = 'ceo');

-- Cashier Access (Transactions Read/Write, Branch Expenses Log)
CREATE POLICY cashier_transactions ON transactions FOR ALL USING (auth.jwt() ->> 'role' = 'cashier');
CREATE POLICY cashier_expenses ON branch_expenses FOR INSERT WITH CHECK (auth.jwt() ->> 'role' = 'cashier');

-- Storekeeper Access (Logistics Dispatches Read/Update)
CREATE POLICY storekeeper_logistics ON logistics FOR ALL USING (auth.jwt() ->> 'role' = 'storekeeper');

-- Public Read Access for Demo Presentations
CREATE POLICY public_read_inventory ON inventory FOR SELECT USING (true);
CREATE POLICY public_read_branches ON branches FOR SELECT USING (true);

-- ====================================================================
-- SEED DATA
-- ====================================================================
INSERT INTO branches (branch_id, name, location) VALUES 
('b1111111-1111-1111-1111-111111111111', 'Nairobi Central HQ', 'CBD Commercial Street'),
('b2222222-2222-2222-2222-222222222222', 'Mombasa Hub', 'Nyali Complex'),
('b3333333-3333-3333-3333-333333333333', 'Kisumu Retail', 'Oginga Odinga Way')
ON CONFLICT DO NOTHING;

INSERT INTO users (user_id, branch_id, full_name, role, pin_code, base_salary, mpesa_phone) VALUES
('u1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 'Dr. Vance Vastage', 'ceo', '1111', 250000.00, '+254700111111'),
('u2222222-2222-2222-2222-222222222222', 'b1111111-1111-1111-1111-111111111111', 'Sarah Jenkins', 'cashier', '2222', 55000.00, '+254712345678'),
('u3333333-3333-3333-3333-333333333333', 'b2222222-2222-2222-2222-222222222222', 'David Omondi', 'storekeeper', '3333', 48000.00, '+254798765432')
ON CONFLICT DO NOTHING;

INSERT INTO inventory (item_id, name, total_stock, unit_price, low_stock_threshold, batch_number, expiry_date) VALUES
('i1111111-1111-1111-1111-111111111111', 'Amoxicillin 500mg (Box of 100)', 4500, 1200.00, 1500, 'BAT-AMX-2026A', CURRENT_DATE + INTERVAL '240 days'),
('i2222222-2222-2222-2222-222222222222', 'Paracetamol 500mg Bulk Pack', 8200, 350.00, 2000, 'BAT-PCM-2026B', CURRENT_DATE + INTERVAL '180 days'),
('i3333333-3333-3333-3333-333333333333', 'Ciprofloxacin 500mg', 850, 1850.00, 1500, 'BAT-CIP-2025X', CURRENT_DATE + INTERVAL '40 days'),
('i4444444-4444-4444-4444-444444444444', 'Insulin Glargine 100IU/ml', 320, 2950.00, 500, 'BAT-INS-2025Z', CURRENT_DATE + INTERVAL '25 days')
ON CONFLICT DO NOTHING;

INSERT INTO b2b_debtors (debtor_id, clinic_name, phone_number, total_owed, due_date, status) VALUES
('d1111111-1111-1111-1111-111111111111', 'St. Mary Community Hospital', '+254712345678', 185000.00, CURRENT_DATE - INTERVAL '7 days', 'overdue'),
('d2222222-2222-2222-2222-222222222222', 'Neema Medical Center', '+254722998877', 92000.00, CURRENT_DATE + INTERVAL '14 days', 'active')
ON CONFLICT DO NOTHING;
