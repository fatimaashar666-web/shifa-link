-- Ensure diagnostic_bookings table exists before proceeding
CREATE TABLE IF NOT EXISTS "diagnostic_bookings" (
    "id" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "diagnostic_bookings_pkey" PRIMARY KEY ("id")
);

-- Create diagnostic_services if not exists
CREATE TABLE IF NOT EXISTS "diagnostic_services" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "type" "OrgType" NOT NULL,
    "category" TEXT NOT NULL,
    "basePrice" DECIMAL(10,2),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "diagnostic_services_pkey" PRIMARY KEY ("id")
);

-- Create diagnostic_service_locations if not exists
CREATE TABLE IF NOT EXISTS "diagnostic_service_locations" (
    "id" TEXT NOT NULL,
    "serviceId" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "locationId" TEXT,
    "price" DECIMAL(10,2) NOT NULL,
    "currency" TEXT NOT NULL DEFAULT 'PKR',
    "isAvailable" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "diagnostic_service_locations_pkey" PRIMARY KEY ("id")
);

DROP INDEX IF EXISTS "diagnostic_service_locations_serviceId_organizationId_key";

-- AlterTable (guard against column already existing via IF NOT EXISTS equivalent)
ALTER TABLE "diagnostic_bookings" ADD COLUMN IF NOT EXISTS "diagnosticLocationId" TEXT;

-- Columns currency and locationId already added in previous migration; no action needed.

-- AlterTable
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "code" TEXT;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "fastingHours" INTEGER;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "fastingRequired" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "imageUrl" TEXT;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "isActive" BOOLEAN NOT NULL DEFAULT true;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "isFeatured" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "isPopular" BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "modality" TEXT;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "sampleType" TEXT;
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "searchKeywords" TEXT[] DEFAULT ARRAY[]::TEXT[];
ALTER TABLE "diagnostic_services" ADD COLUMN IF NOT EXISTS "shortDescription" TEXT;
ALTER TABLE "diagnostic_services" ALTER COLUMN "basePrice" DROP NOT NULL;

-- CreateTable
CREATE TABLE "diagnostic_locations" (
    "id" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "city" TEXT NOT NULL DEFAULT 'Karachi',
    "area" TEXT,
    "postalCode" TEXT,
    "phone" TEXT,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "supportsHomeCollection" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "diagnostic_locations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "diagnostic_packages" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "description" TEXT,
    "category" TEXT NOT NULL,
    "type" "OrgType" NOT NULL,
    "imageUrl" TEXT,
    "basePrice" DECIMAL(10,2) NOT NULL,
    "discountedPrice" DECIMAL(10,2),
    "totalTests" INTEGER NOT NULL DEFAULT 0,
    "isFeatured" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "diagnostic_packages_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "diagnostic_package_items" (
    "id" TEXT NOT NULL,
    "packageId" TEXT NOT NULL,
    "serviceId" TEXT NOT NULL,

    CONSTRAINT "diagnostic_package_items_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "diagnostic_locations_organizationId_idx" ON "diagnostic_locations"("organizationId");

-- CreateIndex
CREATE INDEX "diagnostic_locations_city_area_idx" ON "diagnostic_locations"("city", "area");

-- CreateIndex
CREATE UNIQUE INDEX "diagnostic_packages_slug_key" ON "diagnostic_packages"("slug");

-- CreateIndex
CREATE INDEX "diagnostic_packages_type_category_idx" ON "diagnostic_packages"("type", "category");

-- CreateIndex
CREATE INDEX "diagnostic_packages_isActive_isFeatured_idx" ON "diagnostic_packages"("isActive", "isFeatured");

-- CreateIndex
CREATE INDEX "diagnostic_package_items_serviceId_idx" ON "diagnostic_package_items"("serviceId");

-- CreateIndex
CREATE UNIQUE INDEX "diagnostic_package_items_packageId_serviceId_key" ON "diagnostic_package_items"("packageId", "serviceId");

-- CreateIndex
CREATE INDEX "diagnostic_bookings_diagnosticLocationId_idx" ON "diagnostic_bookings"("diagnosticLocationId");

-- CreateIndex
CREATE INDEX "diagnostic_service_locations_locationId_idx" ON "diagnostic_service_locations"("locationId");

-- CreateIndex
CREATE UNIQUE INDEX "diagnostic_service_locations_serviceId_locationId_key" ON "diagnostic_service_locations"("serviceId", "locationId");

-- CreateIndex
CREATE UNIQUE INDEX "diagnostic_services_code_key" ON "diagnostic_services"("code");

-- CreateIndex
CREATE INDEX "diagnostic_services_isActive_isPopular_idx" ON "diagnostic_services"("isActive", "isPopular");

-- CreateIndex
CREATE INDEX "diagnostic_services_modality_idx" ON "diagnostic_services"("modality");

-- AddForeignKey
ALTER TABLE "diagnostic_locations" ADD CONSTRAINT "diagnostic_locations_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "organizations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagnostic_service_locations" ADD CONSTRAINT "diagnostic_service_locations_locationId_fkey" FOREIGN KEY ("locationId") REFERENCES "diagnostic_locations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagnostic_package_items" ADD CONSTRAINT "diagnostic_package_items_packageId_fkey" FOREIGN KEY ("packageId") REFERENCES "diagnostic_packages"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagnostic_package_items" ADD CONSTRAINT "diagnostic_package_items_serviceId_fkey" FOREIGN KEY ("serviceId") REFERENCES "diagnostic_services"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "diagnostic_bookings" ADD CONSTRAINT "diagnostic_bookings_diagnosticLocationId_fkey" FOREIGN KEY ("diagnosticLocationId") REFERENCES "diagnostic_locations"("id") ON DELETE SET NULL ON UPDATE CASCADE;
