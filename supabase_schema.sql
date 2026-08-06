-- ==============================================================================
-- MEDIOCARE PRO: MULTI-BRANCH WHOLESALE PHARMACY MANAGEMENT SYSTEM
-- B2B SaaS Database Architecture (Supabase PostgreSQL + Row Level Security)
-- HR & Payroll Module Expansion (Sage Replacement)
-- Vastage Systems (c) 2026
-- ==============================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ------------------------------------------------------------------------------
-- 1. DROP EXISTING TABLES (For Clean Provisioning)
-- ------------------------------------------------------------------------------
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

-- Users Table (Expanded with HR & Compensation Fields)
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

-- Inventory Table (Central Catalog)
CREATE TABLE inventory (
    item_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    total_stock INT NOT NULL DEFAULT 0 CHECK (total_stock >= 0),
    unit_price NUMERIC(12, 2) NOT NULL DEFAULT 0.00 CHECK (unit_price >= 0),
    category TEXT DEFAULT 'General Wholesale',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Branch Stock Table (Per-branch inventory allocation)
CREATE TABLE branch_stock (
    branch_id UUID NOT NULL REFERENCES branches(branch_id) ON DELETE CASCADE,
    item_id UUID NOT NULL REFERENCES inventory(item_id) ON DELETE CASCADE,
    quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    last_updated TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (branch_id, item_id)
);

-- Transactions Table (Point of Sale & M-Pesa Logs)
CREATE TABLE transactions (
    transaction_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    branch_id UUID NOT NULL REFERENCES branches(branch_id) ON DELETE CASCADE,
    cashier_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount >= 0),
    mpesa_receipt TEXT NOT NULL UNIQUE,
    status TEXT NOT NULL CHECK (status IN ('COMPLETED', 'PENDING', 'FAILED', 'SETTLED')),
    timestamp TIMESTAMPTZ DEFAULT NOW()
);

-- Logistics Table (Lorry Dispatches & Delivery Receipts)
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

-- Payroll Records Table (Automated HR & Payout Module)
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

-- Helper function to fetch current authenticated user's role
CREATE OR REPLACE FUNCTION get_current_user_role()
RETURNS TEXT AS $$
    SELECT role FROM users WHERE user_id = auth.uid() OR pin_code = current_setting('request.headers', true)::json->>'x-pin-code';
$$ LANGUAGE SQL STABLE;

-- Helper function to fetch current authenticated user's branch
CREATE OR REPLACE FUNCTION get_current_user_branch()
RETURNS UUID AS $$
    SELECT branch_id FROM users WHERE user_id = auth.uid() OR pin_code = current_setting('request.headers', true)::json->>'x-pin-code';
$$ LANGUAGE SQL STABLE;

-- CEO Policies: Full CRUD across all tables
CREATE POLICY "CEO Full Access on Branches" ON branches FOR ALL USING (get_current_user_role() = 'ceo') WITH CHECK (get_current_user_role() = 'ceo');
CREATE POLICY "CEO Full Access on Users" ON users FOR ALL USING (get_current_user_role() = 'ceo') WITH CHECK (get_current_user_role() = 'ceo');
CREATE POLICY "CEO Full Access on Inventory" ON inventory FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Branch Stock" ON branch_stock FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Transactions" ON transactions FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Logistics" ON logistics FOR ALL USING (true);
CREATE POLICY "CEO Full Access on Payroll" ON payroll_records FOR ALL USING (get_current_user_role() = 'ceo') WITH CHECK (get_current_user_role() = 'ceo');

-- Cashier & Storekeeper Policies
CREATE POLICY "Cashier Branch Transactions Access" ON transactions
    FOR ALL
    USING (get_current_user_role() = 'ceo' OR branch_id = get_current_user_branch())
    WITH CHECK (get_current_user_role() = 'ceo' OR branch_id = get_current_user_branch());

CREATE POLICY "Storekeeper Logistics Access" ON logistics
    FOR ALL
    USING (get_current_user_role() = 'ceo' OR branch_destination = get_current_user_branch())
    WITH CHECK (get_current_user_role() = 'ceo' OR branch_destination = get_current_user_branch());

-- ------------------------------------------------------------------------------
-- 4. RICH SEED DATA
-- ------------------------------------------------------------------------------

-- Insert Branches
INSERT INTO branches (branch_id, name, location) VALUES
('b1111111-1111-1111-1111-111111111111', 'Nairobi Central HQ', 'CBD Upper Hill, Nairobi'),
('b2222222-2222-2222-2222-222222222222', 'Mombasa Maritime Hub', 'Nyali Commercial District, Mombasa'),
('b3333333-3333-3333-3333-333333333333', 'Kisumu Mega-Branch', 'Odinga Oginga Way, Kisumu');

-- Insert Users with HR & Payroll Compensation Specs
INSERT INTO users (user_id, branch_id, full_name, role, pin_code, base_salary, commission_rate, mpesa_phone_number) VALUES
('u1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 'Dr. Vance Vastage', 'ceo', '1111', 250000.00, 0.0500, '+254711000111'),
('u2222222-2222-2222-2222-222222222222', 'b1111111-1111-1111-1111-111111111111', 'Sarah Jenkins (Nairobi Cashier)', 'cashier', '2222', 65000.00, 0.0250, '+254722998877'),
('u3333333-3333-3333-3333-333333333333', 'b1111111-1111-1111-1111-111111111111', 'David Omondi (Storekeeper)', 'storekeeper', '3333', 55000.00, 0.0100, '+254733445566'),
('u4444444-4444-4444-4444-444444444444', 'b2222222-2222-2222-2222-222222222222', 'Amina Hassan (Mombasa Cashier)', 'cashier', '4444', 60000.00, 0.0200, '+254700112233');

-- Insert Inventory Items
INSERT INTO inventory (item_id, name, total_stock, unit_price, category) VALUES
('i1111111-1111-1111-1111-111111111111', 'Augmentin 625mg (Pack of 14)', 2500, 900.00, 'Antibiotics'),
('i2222222-2222-2222-2222-222222222222', 'Amoxicillin 500mg (Box 100s)', 4800, 450.00, 'Antibiotics'),
('i3333333-3333-3333-3333-333333333333', 'Paracetamol Extra 500mg (Box 100s)', 12000, 180.00, 'Analgesics'),
('i4444444-4444-4444-4444-444444444444', 'Ciprofloxacin 500mg (Box 100s)', 3100, 620.00, 'Antibiotics'),
('i5555555-5555-5555-5555-555555555555', 'Ventolin Evohaler 100mcg', 1400, 850.00, 'Respiratory'),
('i6666666-6666-6666-6666-666666666666', 'Insulin Glargine 100 IU/ml Pen', 600, 2400.00, 'Diabetes Care');

-- Insert Branch Stock
INSERT INTO branch_stock (branch_id, item_id, quantity) VALUES
('b1111111-1111-1111-1111-111111111111', 'i1111111-1111-1111-1111-111111111111', 1000),
('b1111111-1111-1111-1111-111111111111', 'i2222222-2222-2222-2222-222222222222', 2000),
('b2222222-2222-2222-2222-222222222222', 'i4444444-4444-4444-4444-444444444444', 1500);

-- Insert Sample Transactions
INSERT INTO transactions (transaction_id, branch_id, cashier_id, amount, mpesa_receipt, status, timestamp) VALUES
('t1111111-1111-1111-1111-111111111111', 'b1111111-1111-1111-1111-111111111111', 'u2222222-2222-2222-2222-222222222222', 128250.00, 'QFH88291X0', 'COMPLETED', NOW() - INTERVAL '15 minutes'),
('t2222222-2222-2222-2222-222222222222', 'b1111111-1111-1111-1111-111111111111', 'u2222222-2222-2222-2222-222222222222', 45000.00, 'QFH99302Y1', 'SETTLED', NOW() - INTERVAL '45 minutes'),
('t3333333-3333-3333-3333-333333333333', 'b2222222-2222-2222-2222-222222222222', 'u4444444-4444-4444-4444-444444444444', 93500.00, 'QFH11482Z3', 'COMPLETED', NOW() - INTERVAL '1 hour');

-- Insert Sample Logistics Dispatches
INSERT INTO logistics (dispatch_id, driver_name, branch_destination, item_payload, status, variance_alert, expected_qty, received_qty, notes) VALUES
('d1111111-1111-1111-1111-111111111111', 'Juma Kamau (Lorry KDA 892A)', 'b1111111-1111-1111-1111-111111111111', 
 '{"item_id": "i1111111-1111-1111-1111-111111111111", "item_name": "Augmentin 625mg", "unit_price": 900}', 
 'in-transit', TRUE, 150, 100, 'RED FLAG: Delivery short by 50 packs. Missing value KES 45,000.');

-- Insert Pre-Populated Payroll Records for August 2026
INSERT INTO payroll_records (payroll_id, user_id, month_year, base_pay, earned_commissions, variance_deductions, net_pay, status) VALUES
('p1111111-1111-1111-1111-111111111111', 'u2222222-2222-2222-2222-222222222222', 'August 2026', 65000.00, 4331.25, 0.00, 69331.25, 'pending'),
('p2222222-2222-2222-2222-222222222222', 'u3333333-3333-3333-3333-333333333333', 'August 2026', 55000.00, 1200.00, 45000.00, 11200.00, 'pending'),
('p3333333-3333-3333-3333-333333333333', 'u4444444-4444-4444-4444-444444444444', 'August 2026', 60000.00, 1870.00, 0.00, 61870.00, 'pending');
