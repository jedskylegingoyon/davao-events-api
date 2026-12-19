
// ==========================================
// 1. IMPORTS
// ==========================================

import { Hono } from 'hono'
import { cors } from 'hono/cors'


// ==========================================
// 2. ENVIRONMENT BINDINGS
// ==========================================

export type Env = {
  DB: D1Database
  EVENT_MEDIA: R2Bucket
  APP_ENV: string
  R2_PUBLIC_BASE_URL: string
  JWT_SECRET: string
}


// ==========================================
// 3. INITIALIZE HONO APPLICATION
// ==========================================

const app = new Hono<{ Bindings: Env }>()

// Enable CORS
app.use('/*', cors())


// ==========================================
// 4. HEALTH CHECK ROUTE
// ==========================================

app.get('/health', async (c) => {
  const categories = await c.env.DB
    .prepare('SELECT COUNT(*) AS count FROM categories')
    .first<{ count: number }>()

  const events = await c.env.DB
    .prepare('SELECT COUNT(*) AS count FROM events')
    .first<{ count: number }>()

  const bucketCheck = await c.env.EVENT_MEDIA.list({ limit: 1 })

  return c.json({
    status: 'ok',
    environment: c.env.APP_ENV,
    d1_categories: categories?.count ?? 0,
    d1_events: events?.count ?? 0,
    r2_ready: Array.isArray(bucketCheck.objects),
    jwt_secret_loaded: Boolean(c.env.JWT_SECRET),
  })
})


// ==========================================
// 5. CATEGORIES ROUTE
// ==========================================

app.get('/categories', async (c) => {
  const { results } = await c.env.DB
    .prepare(
      'SELECT id, name, slug, description FROM categories ORDER BY id ASC'
    )
    .all()

  return c.json(results)
})


// ==========================================
// 6. EVENTS ROUTE
// ==========================================

app.get('/events', async (c) => {
  // Get query parameters
  const categorySlug = c.req.query('category')
  const province = c.req.query('province')

  // Base SQL query
  let query = `
    SELECT
      e.*,
      c.name AS category_name,
      c.slug AS category_slug
    FROM events e
    JOIN categories c ON e.category_id = c.id
    WHERE 1=1
  `

  // Query parameters
  const params: (string | number)[] = []

  // Filter by category
  if (categorySlug) {
    query += ' AND c.slug = ?'
    params.push(categorySlug)
  }

  // Filter by province
  if (province) {
    query += ' AND e.province = ?'
    params.push(province)
  }

  // Sort events by date and time
  query += ' ORDER BY e.start_date ASC, e.start_time ASC'

  // Execute query
  const { results } = await c.env.DB
    .prepare(query)
    .bind(...params)
    .all()

  return c.json(results)
})


// ==========================================
// 7. EXPORT APPLICATION
// ==========================================

export default app

app.get('/', (c) => c.text('hello jeds'))
