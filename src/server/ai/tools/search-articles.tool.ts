/**
 * AI Tool 3: Editorial Health Articles & Sanity FAQ Lookup.
 * Rule: ADR-05 compliant — strictly typed Zod input/output.
 */
import 'server-only'

import { z } from 'zod'
import { getPublishedArticles, getFaqs } from '@/lib/sanity/client'
import { getLocalizedValue } from '@/lib/sanity/localization'

export const SearchArticlesToolInputSchema = z.object({
  topic: z.string().trim().min(1).max(120).describe('Health topic or keyword, e.g. "hypertension", "fasting", "telehealth", "blood test"'),
  locale: z.string().default('en').describe('Preferred language code: en, ur, ar, de, fr, ja'),
})

export type SearchArticlesToolInput = z.infer<typeof SearchArticlesToolInputSchema>

export const ArticleSummarySchema = z.object({
  id: z.string(),
  title: z.string(),
  slug: z.string(),
  category: z.string(),
  excerpt: z.string().optional(),
})

export type ArticleSummary = z.infer<typeof ArticleSummarySchema>

export async function searchArticlesTool(input: SearchArticlesToolInput): Promise<{
  articles: ArticleSummary[]
  faqs: Array<{ question: string; answerText: string }>
}> {
  const parsed = SearchArticlesToolInputSchema.parse(input)
  const q = parsed.topic.toLowerCase()
  const terms = q.split(/\s+/).filter((term) => term.length >= 3)
  const scoreMatch = (...values: Array<string | undefined>) => {
    const text = values.filter(Boolean).join(' ').toLowerCase()
    return (terms.length > 0 ? terms : [q]).reduce(
      (score, term) => score + Number(text.includes(term)),
      0,
    )
  }

  const [articles, faqs] = await Promise.all([
    getPublishedArticles(),
    getFaqs(),
  ])

  const matchingArticles: ArticleSummary[] = articles
    .map((a) => ({
      article: a,
      score: scoreMatch(
        getLocalizedValue(a.title, 'en'),
        getLocalizedValue(a.excerpt, 'en'),
        ...(a.tags ?? []),
      ),
    }))
    .filter(({ score }) => score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, 5)
    .map(({ article: a }) => {
      const title = getLocalizedValue(a.title, parsed.locale) || 'Article'
      const excerpt = getLocalizedValue(a.excerpt, parsed.locale)?.slice(0, 500)
      return {
        id: a._id,
        title: title.slice(0, 200),
        slug: a.slug.current,
        category: a.category.slice(0, 100),
        excerpt,
      }
    })

  const matchingFaqs = faqs
    .map((faq) => ({
      faq,
      score: scoreMatch(getLocalizedValue(faq.question, 'en'), faq.category),
    }))
    .filter(({ score }) => score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, 5)
    .map(({ faq: f }) => {
      const question = getLocalizedValue(f.question, parsed.locale) || ''
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      const answerBlocks = (f.answer as any)[parsed.locale] || (f.answer as any).en || []
      // eslint-disable-next-line @typescript-eslint/no-explicit-any
      const answerText = answerBlocks.map((b: any) => b.children?.map((c: any) => c.text).join('')).join('\n').slice(0, 1500)
      return {
        question: question.slice(0, 300),
        answerText,
      }
    })

  return {
    articles: matchingArticles,
    faqs: matchingFaqs,
  }
}
