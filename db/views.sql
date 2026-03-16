-- SQL Views for UI (plural names, prefix View)

-- ViewCustomers
CREATE OR REPLACE VIEW "ViewCustomers" AS
SELECT
  c."Id" AS "CustomerId",
  c."CustomerName",
  co."CompanyName",
  (p."FirstName" || ' ' || p."LastName") AS "PersonName",
  c."Email",
  c."Phone",
  c."TenantId"
FROM "Customer" c
LEFT JOIN "Company" co ON c."CompanyId" = co."Id"
LEFT JOIN "Person" p ON c."PersonId" = p."Id";

-- ViewOrders
CREATE OR REPLACE VIEW "ViewOrders" AS
SELECT
  o."Id" AS "OrderId",
  o."OrderDate",
  c."CustomerName",
  o."TotalAmount",
  o."Status",
  (SELECT COUNT(*) FROM "OrderItem" oi WHERE oi."OrderId" = o."Id") AS "OrderItemCount",
  (SELECT COUNT(*) FROM "Ticket" t WHERE t."OrderId" = o."Id") AS "TicketCount",
  o."TenantId"
FROM "Order" o
LEFT JOIN "Customer" c ON o."CustomerId" = c."Id";

-- ViewTickets
CREATE OR REPLACE VIEW "ViewTickets" AS
SELECT
  t."TicketNumber",
  t."PassengerName",
  t."Origin",
  t."Destination",
  t."DepartureDate",
  t."TicketStatus",
  o."Id" AS "OrderNumber",
  t."TenantId"
FROM "Ticket" t
LEFT JOIN "Order" o ON t."OrderId" = o."Id";

-- ViewInvoices
CREATE OR REPLACE VIEW "ViewInvoices" AS
SELECT
  i."InvoiceNumber",
  c."CustomerName",
  o."Id" AS "OrderNumber",
  i."InvoiceDate",
  i."TotalAmount",
  i."Status",
  i."DateExportedToERP",
  (i."DateExportedToERP" IS NOT NULL) AS "ExportedToERP",
  i."TenantId"
FROM "Invoice" i
LEFT JOIN "Customer" c ON i."CustomerId" = c."Id"
LEFT JOIN "Order" o ON i."OrderId" = o."Id";

-- Note: Views include TenantId so RLS can be applied on the views if necessary.
