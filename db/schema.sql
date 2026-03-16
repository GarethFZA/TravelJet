-- Supabase schema for TravelJet SaaS
-- Tables follow naming standards (PascalCase, singular). All business tables include TenantId.

-- Tenant
CREATE TABLE IF NOT EXISTS "Tenant" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantName" text NOT NULL,
  "CreatedDate" timestamptz DEFAULT now()
);

-- Company
CREATE TABLE IF NOT EXISTS "Company" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "CompanyName" text NOT NULL,
  "VatNumber" text,
  "RegistrationNumber" text,
  "Address" text,
  "City" text,
  "Country" text,
  "Email" text,
  "Phone" text,
  "CreatedDate" timestamptz DEFAULT now()
);

-- Person
CREATE TABLE IF NOT EXISTS "Person" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "FirstName" text NOT NULL,
  "LastName" text NOT NULL,
  "Email" text,
  "Phone" text,
  "DateOfBirth" date,
  "PassportNumber" text,
  "Nationality" text,
  "CreatedDate" timestamptz DEFAULT now()
);

-- Customer
CREATE TABLE IF NOT EXISTS "Customer" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "CustomerName" text NOT NULL,
  "CompanyId" uuid REFERENCES "Company"("Id"),
  "PersonId" uuid REFERENCES "Person"("Id"),
  "Email" text,
  "Phone" text,
  "Address" text,
  "VatNumber" text,
  "CreatedDate" timestamptz DEFAULT now(),
  CONSTRAINT customer_company_or_person CHECK (
    ("CompanyId" IS NOT NULL)::int + ("PersonId" IS NOT NULL)::int = 1
  )
);

-- Security tables
CREATE TABLE IF NOT EXISTS "User" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "SupabaseUserId" uuid REFERENCES auth.users(id) ON DELETE CASCADE,
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "FirstName" text,
  "LastName" text,
  "Email" text,
  "IsActive" boolean DEFAULT true,
  "CreatedDate" timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS "Group" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "GroupName" text NOT NULL
);

CREATE TABLE IF NOT EXISTS "SecurityItem" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "ItemName" text NOT NULL,
  "Description" text
);

CREATE TABLE IF NOT EXISTS "GroupSecurityItem" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "GroupId" uuid NOT NULL REFERENCES "Group"("Id") ON DELETE CASCADE,
  "SecurityItemId" uuid NOT NULL REFERENCES "SecurityItem"("Id") ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS "UserGroup" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "UserId" uuid NOT NULL REFERENCES "User"("Id") ON DELETE CASCADE,
  "GroupId" uuid NOT NULL REFERENCES "Group"("Id") ON DELETE CASCADE
);

-- Order
CREATE TABLE IF NOT EXISTS "Order" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "TravelPortOrderId" text UNIQUE,
  "CustomerId" uuid REFERENCES "Customer"("Id"),
  "OrderDate" timestamptz DEFAULT now(),
  "Currency" text DEFAULT 'USD',
  "TotalAmount" numeric(14,2) DEFAULT 0,
  "Status" text,
  "CreatedDate" timestamptz DEFAULT now()
);

-- OrderItem
CREATE TABLE IF NOT EXISTS "OrderItem" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "OrderId" uuid NOT NULL REFERENCES "Order"("Id") ON DELETE CASCADE,
  "ItemType" text,
  "Description" text,
  "Quantity" integer DEFAULT 1,
  "UnitPrice" numeric(14,2) DEFAULT 0,
  "TotalAmount" numeric(14,2) DEFAULT 0,
  "CreatedDate" timestamptz DEFAULT now()
);

-- Ticket
CREATE TABLE IF NOT EXISTS "Ticket" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "OrderId" uuid REFERENCES "Order"("Id"),
  "OrderItemId" uuid REFERENCES "OrderItem"("Id"),
  "TicketNumber" text UNIQUE,
  "PassengerName" text,
  "FlightNumber" text,
  "Origin" text,
  "Destination" text,
  "DepartureDate" timestamptz,
  "TicketAmount" numeric(14,2) DEFAULT 0,
  "TaxAmount" numeric(14,2) DEFAULT 0,
  "TotalAmount" numeric(14,2) DEFAULT 0,
  "TicketStatus" text,
  "CreatedDate" timestamptz DEFAULT now()
);

-- TicketReissue
CREATE TABLE IF NOT EXISTS "TicketReissue" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "OriginalTicketId" uuid NOT NULL REFERENCES "Ticket"("Id"),
  "NewTicketId" uuid REFERENCES "Ticket"("Id"),
  "ReissueDate" timestamptz DEFAULT now(),
  "AdditionalFare" numeric(14,2) DEFAULT 0,
  "AdditionalTax" numeric(14,2) DEFAULT 0,
  "Reason" text
);

-- TicketRefund
CREATE TABLE IF NOT EXISTS "TicketRefund" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "TicketId" uuid NOT NULL REFERENCES "Ticket"("Id"),
  "RefundDate" timestamptz DEFAULT now(),
  "RefundAmount" numeric(14,2) DEFAULT 0,
  "RefundTax" numeric(14,2) DEFAULT 0,
  "RefundReason" text
);

-- Commission
CREATE TABLE IF NOT EXISTS "Commission" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "TicketId" uuid NOT NULL REFERENCES "Ticket"("Id"),
  "CommissionPercent" numeric(5,2),
  "CommissionAmount" numeric(14,2),
  "CommissionStatus" text
);

-- Invoice
CREATE TABLE IF NOT EXISTS "Invoice" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "InvoiceNumber" text UNIQUE,
  "CustomerId" uuid REFERENCES "Customer"("Id"),
  "OrderId" uuid REFERENCES "Order"("Id"),
  "InvoiceDate" timestamptz DEFAULT now(),
  "Subtotal" numeric(14,2) DEFAULT 0,
  "TaxAmount" numeric(14,2) DEFAULT 0,
  "TotalAmount" numeric(14,2) DEFAULT 0,
  "Status" text,
  "DateExportedToERP" timestamptz,
  "ERPInvoiceId" text,
  "CreatedDate" timestamptz DEFAULT now()
);

-- InvoiceLine
CREATE TABLE IF NOT EXISTS "InvoiceLine" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "InvoiceId" uuid NOT NULL REFERENCES "Invoice"("Id") ON DELETE CASCADE,
  "OrderItemId" uuid REFERENCES "OrderItem"("Id"),
  "Description" text,
  "Quantity" integer DEFAULT 1,
  "UnitPrice" numeric(14,2) DEFAULT 0,
  "LineTotal" numeric(14,2) DEFAULT 0
);

-- FinancialTransaction (Phase 2)
CREATE TABLE IF NOT EXISTS "FinancialTransaction" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "TransactionDate" timestamptz DEFAULT now(),
  "TransactionType" text,
  "ReferenceType" text,
  "ReferenceId" uuid,
  "DebitAmount" numeric(14,2) DEFAULT 0,
  "CreditAmount" numeric(14,2) DEFAULT 0,
  "Currency" text DEFAULT 'USD',
  "Description" text
);

-- BSP Statement
CREATE TABLE IF NOT EXISTS "BspStatement" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "StatementDate" date,
  "AirlineCode" text,
  "TotalSales" numeric(14,2) DEFAULT 0,
  "TotalRefunds" numeric(14,2) DEFAULT 0,
  "TotalCommission" numeric(14,2) DEFAULT 0,
  "CreatedDate" timestamptz DEFAULT now()
);

-- BspTransaction
CREATE TABLE IF NOT EXISTS "BspTransaction" (
  "Id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  "TenantId" uuid NOT NULL REFERENCES "Tenant"("Id") ON DELETE CASCADE,
  "BspStatementId" uuid NOT NULL REFERENCES "BspStatement"("Id") ON DELETE CASCADE,
  "TicketNumber" text,
  "TransactionType" text,
  "Amount" numeric(14,2) DEFAULT 0,
  "CommissionAmount" numeric(14,2) DEFAULT 0,
  "MatchedTicketId" uuid REFERENCES "Ticket"("Id")
);

-- Indexes for performance
CREATE INDEX IF NOT EXISTS idx_Tenant_TenantId ON "Tenant"("Id");
CREATE INDEX IF NOT EXISTS idx_Order_TenantId_OrderDate ON "Order"("TenantId","OrderDate");
CREATE INDEX IF NOT EXISTS idx_Invoice_TenantId_InvoiceDate ON "Invoice"("TenantId","InvoiceDate");
CREATE INDEX IF NOT EXISTS idx_Ticket_TenantId_TicketNumber ON "Ticket"("TenantId","TicketNumber");
CREATE INDEX IF NOT EXISTS idx_Customer_TenantId ON "Customer"("TenantId");

-- Row Level Security: Enable RLS on business tables and provide example policies.

-- Utility: map supabase user to Tenant via "User" table. Admins must insert user rows.

-- Enable RLS
ALTER TABLE IF EXISTS "Company" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "Person" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "Customer" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "Order" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "OrderItem" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "Ticket" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "Invoice" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "InvoiceLine" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "Commission" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "TicketRefund" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "TicketReissue" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "BspStatement" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "BspTransaction" ENABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS "FinancialTransaction" ENABLE ROW LEVEL SECURITY;

-- Policy template: allow access only to rows matching the TenantId of the calling user.
-- This assumes an entry exists in "User" table linking auth.uid() to TenantId.

-- Function to get tenant id for current supabase user
CREATE OR REPLACE FUNCTION public.get_current_tenant_id()
RETURNS uuid AS $$
  SELECT "TenantId" FROM "User" WHERE "SupabaseUserId" = auth.uid() LIMIT 1;
$$ LANGUAGE SQL STABLE;

-- Generic policy for SELECT
DO $$
BEGIN
  -- create policies for key tables if they do not already exist
  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Company' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "Company" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Person' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "Person" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Customer' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "Customer" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Order' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "Order" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'OrderItem' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "OrderItem" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Ticket' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "Ticket" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Invoice' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "Invoice" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'InvoiceLine' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "InvoiceLine" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'BspStatement' AND p.polname = 'tenant_isolation_select'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_select ON "BspStatement" FOR SELECT USING ("TenantId" = public.get_current_tenant_id());';
  END IF;
END$$;

-- Insert/update policies for INSERT/UPDATE/DELETE: require new."TenantId" = current tenant
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Company' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "Company" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Person' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "Person" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Customer' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "Customer" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Order' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "Order" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'OrderItem' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "OrderItem" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Ticket' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "Ticket" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'Invoice' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "Invoice" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'InvoiceLine' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "InvoiceLine" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_policy p
    JOIN pg_class c ON p.polrelid = c.oid
    JOIN pg_namespace n ON c.relnamespace = n.oid
    WHERE n.nspname = 'public' AND c.relname = 'BspStatement' AND p.polname = 'tenant_isolation_insert'
  ) THEN
    EXECUTE 'CREATE POLICY tenant_isolation_insert ON "BspStatement" FOR INSERT WITH CHECK ("TenantId" = public.get_current_tenant_id());';
  END IF;
END$$;

-- Allow authenticated users to use their Supabase auth identity for policies
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM public;

-- Note: Admins should create entries in "User" table mapping auth.users(id) to TenantId.
