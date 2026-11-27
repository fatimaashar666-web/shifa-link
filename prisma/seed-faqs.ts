import { existsSync, readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { Pool } from 'pg'
import { PrismaPg } from '@prisma/adapter-pg'
import { PrismaClient } from '@prisma/client'

function loadEnvFile(filename: string) {
  const envPath = resolve(process.cwd(), filename)
  if (!existsSync(envPath)) return
  const content = readFileSync(envPath, 'utf8')
  for (const line of content.split(/\r?\n/)) {
    const trimmed = line.trim()
    if (!trimmed || trimmed.startsWith('#')) continue
    const separator = trimmed.indexOf('=')
    if (separator <= 0) continue
    const key = trimmed.slice(0, separator).trim()
    let value = trimmed.slice(separator + 1).trim()
    if ((value.startsWith('"') && value.endsWith('"')) || (value.startsWith("'") && value.endsWith("'"))) {
      value = value.slice(1, -1)
    }
    if (!process.env[key]) {
      process.env[key] = value
    }
  }
}

loadEnvFile('.env')
loadEnvFile('.env.local')

if (!process.env.DATABASE_URL) {
  throw new Error('DATABASE_URL is required to seed FAQs.')
}

interface FaqSeedItem {
  slug: string
  category: string
  isQuick?: boolean
  isPublished?: boolean
  sortOrder?: number
  question: Record<string, string>
  answer: Record<string, string>
}

const pool = new Pool({ connectionString: process.env.DATABASE_URL })
const db = new PrismaClient({ adapter: new PrismaPg(pool) })

async function main() {
  const seedPath = resolve(process.cwd(), 'prisma/seed-faqs.json')
  const items = JSON.parse(readFileSync(seedPath, 'utf8')) as FaqSeedItem[]

  let upserted = 0
  for (const item of items) {
    await db.faq.upsert({
      where: { slug: item.slug },
      update: {
        category: item.category,
        question: item.question,
        answer: item.answer,
        isQuick: item.isQuick ?? true,
        isPublished: item.isPublished ?? true,
        sortOrder: item.sortOrder ?? 0,
      },
      create: {
        slug: item.slug,
        category: item.category,
        question: item.question,
        answer: item.answer,
        isQuick: item.isQuick ?? true,
        isPublished: item.isPublished ?? true,
        sortOrder: item.sortOrder ?? 0,
      },
    })
    upserted += 1
  }

  console.log(`Seeded ${upserted} FAQs from prisma/seed-faqs.json.`)
}

main()
  .catch((error) => {
    console.error(error)
    process.exitCode = 1
  })
  .finally(async () => {
    await db.$disconnect()
    await pool.end()
  })
