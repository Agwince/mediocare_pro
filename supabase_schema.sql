-- ==============================================================================
-- MEDIOCARE PRO: MULTI-BRANCH WHOLESALE PHARMACY MANAGEMENT SYSTEM
-- B2B SaaS Database Architecture (Supabase PostgreSQL + Row Level Security)
-- Enterprise Wholesale ERP Features (Sage ERP Replacement)
-- Vastage Systems (c) 2026
-- ==============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ------------------------------------------------------------------------------
-- 1. DROP EXISTING TABLES (For Clean Provisioning)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS purchase_orders CASCADE;
DROP TABLE IF EXISTS b2b_debtors CASCADE;
DROP TABLE IF EXISTS payroll_records CASCADE;
DROP TABLE IF EXISTS logistics CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS branch_stock CASCADE;
DROP TABLE IF EXISTS inventory CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS branches CASCADE;

-- ------------------------------------------------------------------------------
-- 2. TABLE DEFINITIONS
-- ------------------------------------------------------------------------------

-- Branches Table
CREATE TABLE branches (
    branch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    location TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Users Table
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID REFERENCES branches(branch_id) ON DELETE SET NULL,
    full_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('ceo', 'storekeeper', 'cashier')),
    pin_code TEXT NOT NULL UNIQUE,
    base_salary NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (base_salary >= 0),
    commission_rate NUMERIC(5, 4) NOT NULL DEFAULT 0.0000 CHECK (commission_rate >= 0),
    mpesa_phone_number TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Inventory Table (Expanded with Batch Tracking & Expiry Dates)
CREATE TABLE inventory (
    item_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    total_stock INT NOT NULL DEFAULT 0 CHECK (total_stock >= 0),
    unit_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (unit_price >= 0),
    category TEXT DEFAULT 'General Wholesale',
    batch_number TEXT NOT NULL DEFAULT 'BAT-2026-001',
    manufacture_date DATE DEFAULT CURRENT_DATE - INTERVAL '6 months',
    expiry_date DATE DEFAULT CURRENT_DATE + INTERVAL '12 months',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Branch Stock Table (Per-branch inventory allocation with Batch Info)
CREATE TABLE branch_stock (
    branch_id UUID NOT NULL REFERENCES branches(branch_id) ON DELETE CASCADE,
    item_id UUID NOT NULL REFERENCES inventory(item_id) ON DELETE CASCADE,
    quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    batch_number TEXT DEFAULT 'BAT-2026-001',
    expiry_date DATE DEFAULT CURRENT_DATE + INTERVAL '12 months',
    last_updated TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (branch_id, item_id)
);

-- Transactions Table
CREATE TABLE transactions (
    transaction_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID NOT NULL REFERENCES branches(branch_id) ON DELETE CASCADE,
    cashier_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    mpesa_receipt TEXT NOT NULL UNIQUE,
    status TEXT NOT NULL CHECK (status IN ('COMPLETED', 'PENDING', 'FAILED', 'SETTLED')),
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- Logistics Table
CREATE TABLE logistics (
    dispatch_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_name TEXT NOT NULL,
    branch_destination UUID NOT NULL REFERENCES branches(branch_id) ON DELETE CASCADE,
    item_payload JSONB NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('in-transit', 'received', 'flagged')),
    variance_alert BOOLEAN NOT NULL DEFAULT FALSE,
    expected_qty INT NOT NULL DEFAULT 0,
    received_qty INT NOT NULL DEFAULT 0,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Payroll Records Table
CREATE TABLE payroll_records (
    payroll_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    month_year TEXT NOT NULL,
    base_pay NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    earned_commissions NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    variance_deductions NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    net_pay NUMERIC(12, 2) NOT NULL DEFAULT 0.00,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'paid')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- B2B Debtors Table (Clinic Credit Accounts & Credit Ledger)
CREATE TABLE b2b_debtors (
    debtor_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    clinic_name TEXT NOT NULL,
    phone_number TEXT NOT NULL,
    total_owed NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (total_owed >= 0),
    due_date DATE NOT NULL,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'overdue')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Purchase Orders Table (Auto-Procurement System)
CREATE TABLE purchase_orders (
    po_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    supplier_name TEXT NOT NULL,
    item_id UUID NOT NULL REFERENCES inventory(item_id) ON DELETE CASCADE,
    suggested_qty INT NOT NULL DEFAULT 500,
    status TEXT NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'approved', 'ordered')),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ------------------------------------------------------------------------------
-- 3. ROW LEVEL SECURITY (RLS) POLICIES
-- ------------------------------------------------------------------------------

ALTER TABLE branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE branch_stock ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE logistics ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE b2b_debtors ENABLE ROW LEVEL SECURITY;
ALTER TABLE purchase_orders ENABLE ROW LEVEL SECURITY;

-- Helper functions
CREATE OR REPLACE FUNCTION get_current_user_role()
RETURNS TEXT AS $$
    SELECT role FROM users WHERE user_id = auth.uid() OR pin_code = current_setting('request.headers', true)::json->>'x-pin-code';
$$ LANGUAGE SQL STABLE;

CREATE OR REPLACE FUNCTION get_current_user_branch()
RETURNS UUID AS $$
    SELECT branch_id FROM users WHERE user_id = auth.uid() OR pin_code = current_setting('request.headers', true)::json->>'x-pin-code';
$$ LANGUAGE SQL STABLE;

-- CEO Policies
CREATE POLICY "CEO Full Access on Branches" ON branches FOR ALL USING (get_current_user_role() = 'ceo') WITH CHECK (get_current_user_role() = 'ceo');
CREATE POLICY "CEO Full Access on Users" ON users FOR ALL USING (get_current_user_role() = 'ceo') WITH CHECK (get_current_user_role() = 'ceo');
CREATE POLICY "CEO Full Access on Inventory" ON inventory FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Branch Stock" ON branch_stock FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Transactions" ON transactions FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Logistics" ON logistics FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Payroll" ON payroll_records FOR ALL USING (get_current_user_role() = 'ceo') WITH CHECK (get_current_user_role() = 'ceo');
CREATE POLICY "CEO Full Access on B2B Debtors" ON b2b_debtors FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Purchase Orders" ON purchase_orders FOR ALL USING (true);

-- ------------------------------------------------------------------------------
-- 4. RICH SEED DATA
-- ------------------------------------------------------------------------------

-- Insert Branches
INSERT INTO branches (branch_id, name, location) VALUES
('b1111111-1111-1111-1111-111111111111', 'Nairobi Central HQ', 'CBD Upper Hill, Nairobi'),
('b2222222-2222-2222-2222-222222222222', 'Mombasa Maritime Hub', 'Nyali Commercial District, Mombasa'),
('b3333333-3333-3333-3333-333333333333', 'Kisumu Mega-Branch', 'Odinga Oginga Way, Kisumu');

-- Insert Users
INSERT INTO users (user_id, branch_id, full_name, role, pin_code, base_salary, commission_rate, mpesa_phone_number) VALUES
('u1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 'Dr. Vance Vastage', 'ceo', '1111', 250000.00, 0.0500, '+254711000111'),
('u2222222-2222-2222-2222-222222222222', 'b1111111-1111-1111-1111-111111111111', 'Sarah Jenkins (Nairobi Cashier)', 'cashier', '2222', 65000.00, 0.0250, '+254722998877'),
('u3333333-3333-3333-3333-333333333333', 'b1111111-1111-1111-1111-111111111111', 'David Omondi (Storekeeper)', 'storekeeper', '3333', 55000.00, 0.0100, '+254733445566');

-- Insert Inventory Items with Batch Tracking & Expiry Dates (Includes upcoming expiring risk stock)
INSERT INTO inventory (item_id, name, total_stock, unit_price, category, batch_number, manufacture_date, expiry_date) VALUES
('i1111111-1111-1111-1111-111111111111', 'Augmentin 625mg (Pack of 14)', 2500, 900.00, 'Antibiotics', 'BAT-AUG-2026A', CURRENT_DATE - INTERVAL '5 months', CURRENT_DATE + INTERVAL '10 months'),
('i2222222-2222-2222-2222-222222222222', 'Amoxicillin 500mg (Box 100s)', 4800, 450.00, 'Antibiotics', 'BAT-AMX-2026B', CURRENT_DATE - INTERVAL '4 months', CURRENT_DATE + INTERVAL '14 months'),
('i3333333-3333-3333-3333-333333333333', 'Paracetamol Extra 500mg (Box 100s)', 12000, 180.00, 'Analgesics', 'BAT-PCM-2026C', CURRENT_DATE - INTERVAL '3 months', CURRENT_DATE + INTERVAL '18 months'),
('i4444444-4444-4444-4444-444444444444', 'Ciprofloxacin 500mg (Box 100s)', 950, 620.00, 'Antibiotics', 'BAT-CIP-2025X', CURRENT_DATE - INTERVAL '10 months', CURRENT_DATE + INTERVAL '40 days'), -- EXPIRING WITHIN 60 DAYS!
('i5555555-5555-5555-5555-555555555555', 'Ventolin Evohaler 100mcg', 800, 850.00, 'Respiratory', 'BAT-VNT-2026D', CURRENT_DATE - INTERVAL '2 months', CURRENT_DATE + INTERVAL '8 months'),
('i6666666-6666-6666-6666-666666666666', 'Insulin Glargine 100 IU/ml Pen', 450, 2400.00, 'Diabetes Care', 'BAT-INS-2025Z', CURRENT_DATE - INTERVAL '11 months', CURRENT_DATE + INTERVAL '25 days'); -- EXPIRING WITHIN 60 DAYS!

-- Insert Branch Stock
INSERT INTO branch_stock (branch_id, item_id, quantity, batch_number, expiry_date) VALUES
('b1111111-1111-1111-1111-111111111111', 'i1111111-1111-1111-1111-111111111111', 1000, 'BAT-AUG-2026A', CURRENT_DATE + INTERVAL '10 months'),
('b1111111-1111-1111-1111-111111111111', 'i4444444-4444-4444-4444-444444444444', 950, 'BAT-CIP-2025X', CURRENT_DATE + INTERVAL '40 days');

-- Insert B2B Debtors (Clinic Credit Accounts)
INSERT INTO b2b_debtors (debtor_id, clinic_name, phone_number, total_owed, due_date, status) VALUES
('d1111111-1111-1111-1111-111111111111', 'St. Mary Community Hospital', '+254712345678', 185000.00, CURRENT_DATE - INTERVAL '5 days', 'overdue'),
('d2222222-2222-2222-2222-222222222222', 'Avenue Healthcare Clinic', '+254798765432', 92000.00, CURRENT_DATE + INTERVAL '12 days', 'active'),
('d3333333-3333-3333-3333-333333333333', 'Neema Medical Center', '+254722114477', 245000.00, CURRENT_DATE - INTERVAL '14 days', 'overdue');

-- Insert Purchase Orders (Auto-Procurement)
INSERT INTO purchase_orders (po_id, supplier_name, item_id, suggested_qty, status) VALUES
('po111111-1111-1111-1111-111111111111', 'GSK Kenya Distributors', 'i4444444-4444-4444-4444-444444444444', 2000, 'approved'),
('po222222-2222-2222-2222-222222222222', 'Sanofi Aventis Wholesale', 'i6666666-6666-6666-6666-666666666666', 1000, 'draft');
