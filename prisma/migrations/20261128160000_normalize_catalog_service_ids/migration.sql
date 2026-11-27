-- Normalize catalog service IDs to UUIDs required by the booking API.
-- Foreign keys on serviceId use ON UPDATE CASCADE, so existing links and
-- synthetic bookings follow the identifier change.

UPDATE "diagnostic_services"
SET "id" = lower(
  substr(md5('shifalink:diagnostic-service:' || "code"), 1, 8) || '-' ||
  substr(md5('shifalink:diagnostic-service:' || "code"), 9, 4) || '-5' ||
  substr(md5('shifalink:diagnostic-service:' || "code"), 14, 3) || '-8' ||
  substr(md5('shifalink:diagnostic-service:' || "code"), 18, 3) || '-' ||
  substr(md5('shifalink:diagnostic-service:' || "code"), 21, 12)
)
WHERE "code" IS NOT NULL
  AND "id" LIKE 'svc-catalog-%';
