CREATE TABLE "doctor_qualifications" (
    "id" TEXT NOT NULL,
    "doctorId" TEXT NOT NULL,
    "degree" TEXT NOT NULL,
    "institution" TEXT NOT NULL,
    "year" INTEGER NOT NULL,
    CONSTRAINT "doctor_qualifications_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "doctor_qualifications_doctorId_idx"
    ON "doctor_qualifications"("doctorId");

ALTER TABLE "doctor_qualifications"
    ADD CONSTRAINT "doctor_qualifications_doctorId_fkey"
    FOREIGN KEY ("doctorId") REFERENCES "doctor_profiles"("id")
    ON DELETE CASCADE ON UPDATE CASCADE;