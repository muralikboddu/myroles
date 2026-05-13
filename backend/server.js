// ============================================================
// IBCM Role & Teams Service — Backend API
// Node.js + Express + pg
// ============================================================

const express = require('express');
const cors    = require('cors');
const { Pool } = require('pg');

const app = express();
app.use(cors());
app.use(express.json());

const pool = new Pool({
  connectionString: process.env.DATABASE_URL ||
    'postgresql://localhost:5432/ibcm_demo',
});

// -----------------------------------------------
// ROLE SERVICE endpoints
// -----------------------------------------------

// GET /api/roles
app.get('/api/roles', async (req, res) => {
  try {
    const { rows } = await pool.query(
      'SELECT * FROM roles ORDER BY scope, name'
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// POST /api/roles
app.post('/api/roles', async (req, res) => {
  try {
    const { id, name, scope, track, is_interim, scope_type, description } = req.body;
    await pool.query(
      `INSERT INTO roles (id,name,scope,track,is_interim,scope_type,description)
       VALUES ($1,$2,$3,$4,$5,$6,$7)`,
      [id, name, scope, track, is_interim||0, scope_type||null, description||null]
    );
    res.status(201).json({ id });
  } catch (e) { res.status(400).json({ error: e.message }); }
});

// GET /api/roles/:id
app.get('/api/roles/:id', async (req, res) => {
  try {
    const { rows } = await pool.query(
      'SELECT * FROM roles WHERE id = $1',
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ error: 'Role not found' });
    res.json(rows[0]);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// GET /api/labels
app.get('/api/labels', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT * FROM labels ORDER BY name');
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// TEAMS SERVICE endpoints — Groups
// -----------------------------------------------

// POST /api/groups
app.post('/api/groups', async (req, res) => {
  try {
    const { id, name, type, track, label_id, parent_group_id } = req.body;
    await pool.query(
      `INSERT INTO groups (id,name,type,track,label_id,parent_group_id)
       VALUES ($1,$2,$3,$4,$5,$6)`,
      [id, name, type, track, label_id||null, parent_group_id||null]
    );
    res.status(201).json({ id });
  } catch (e) { res.status(400).json({ error: e.message }); }
});

// GET /api/groups?type=Region&track=Geography
app.get('/api/groups', async (req, res) => {
  try {
    const conditions = [];
    const params     = [];
    if (req.query.type) {
      params.push(req.query.type);
      conditions.push(`type = $${params.length}`);
    }
    if (req.query.track) {
      params.push(req.query.track);
      conditions.push(`track = $${params.length}`);
    }
    const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
    const { rows } = await pool.query(
      `SELECT g.*, pg.name AS parent_group_name
       FROM groups g
       LEFT JOIN groups pg ON g.parent_group_id = pg.id
       ${where}
       ORDER BY g.type, g.name`,
      params
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// GET /api/groups/:id
app.get('/api/groups/:id', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT g.*, pg.name AS parent_group_name
       FROM groups g
       LEFT JOIN groups pg ON g.parent_group_id = pg.id
       WHERE g.id = $1`,
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ error: 'Group not found' });
    res.json(rows[0]);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// GET /api/groups/:id/members — all members of a group
app.get('/api/groups/:id/members', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT * FROM v_membership_detail WHERE group_id = $1`,
      [req.params.id]
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// TEAMS SERVICE endpoints — Persons
// -----------------------------------------------

// POST /api/persons
app.post('/api/persons', async (req, res) => {
  try {
    const { id, name, email, initials } = req.body;
    await pool.query(
      `INSERT INTO persons (id,name,email,initials) VALUES ($1,$2,$3,$4)`,
      [id, name, email||null, initials||null]
    );
    res.status(201).json({ id });
  } catch (e) { res.status(400).json({ error: e.message }); }
});

// GET /api/persons
app.get('/api/persons', async (req, res) => {
  try {
    const { rows } = await pool.query(
      'SELECT * FROM persons ORDER BY name'
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// GET /api/persons/:id — person + all memberships
app.get('/api/persons/:id', async (req, res) => {
  try {
    const person = await pool.query(
      'SELECT * FROM persons WHERE id = $1',
      [req.params.id]
    );
    if (!person.rows.length)
      return res.status(404).json({ error: 'Person not found' });

    const memberships = await pool.query(
      `SELECT * FROM v_membership_detail WHERE person_id = $1
       ORDER BY is_primary DESC`,
      [req.params.id]
    );
    res.json({ ...person.rows[0], memberships: memberships.rows });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// TEAMS SERVICE endpoints — Memberships
// -----------------------------------------------

// POST /api/memberships
app.post('/api/memberships', async (req, res) => {
  try {
    const {
      id, person_id, group_id, role_id, track, scope_type,
      is_primary, is_interim, is_future,
      coverage_regions, coverage_countries, coverage_industries
    } = req.body;
    await pool.query(
      `INSERT INTO memberships
         (id,person_id,group_id,role_id,track,scope_type,
          is_primary,is_interim,is_future,
          coverage_regions,coverage_countries,coverage_industries)
       VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12)`,
      [
        id, person_id, group_id, role_id, track, scope_type||null,
        is_primary ? true : false,
        is_interim ? true : false,
        is_future  ? true : false,
        coverage_regions    || null,
        coverage_countries  || null,
        coverage_industries || null,
      ]
    );
    res.status(201).json({ id });
  } catch (e) { res.status(400).json({ error: e.message }); }
});

// GET /api/memberships?personId=&groupId=&track=&scopeType=
app.get('/api/memberships', async (req, res) => {
  try {
    const conditions = [];
    const params     = [];

    if (req.query.personId) {
      params.push(req.query.personId);
      conditions.push(`person_id = $${params.length}`);
    }
    if (req.query.groupId) {
      params.push(req.query.groupId);
      conditions.push(`group_id = $${params.length}`);
    }
    if (req.query.track) {
      params.push(req.query.track);
      conditions.push(`track = $${params.length}`);
    }
    if (req.query.scopeType) {
      params.push(req.query.scopeType);
      conditions.push(`scope_type = $${params.length}`);
    }
    if (req.query.coverageCountry) {
      params.push(req.query.coverageCountry);
      conditions.push(`$${params.length} = ANY(coverage_countries)`);
    }
    if (req.query.coverageRegion) {
      params.push(req.query.coverageRegion);
      conditions.push(`$${params.length} = ANY(coverage_regions)`);
    }
    if (req.query.coverageIndustry) {
      params.push(req.query.coverageIndustry);
      conditions.push(`$${params.length} = ANY(coverage_industries)`);
    }

    const where = conditions.length ? `WHERE ${conditions.join(' AND ')}` : '';
    const { rows } = await pool.query(
      `SELECT * FROM v_membership_detail ${where} ORDER BY is_primary DESC`,
      params
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// ROLL-UP endpoint — key feature
// GET /api/rollup/:personId/:groupId
// -----------------------------------------------
app.get('/api/rollup/:personId/:groupId', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT * FROM fn_rollup_chain($1, $2)`,
      [req.params.personId, req.params.groupId]
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Full roll-up for a person across ALL their memberships
app.get('/api/rollup/:personId', async (req, res) => {
  try {
    const memberships = await pool.query(
      `SELECT group_id, track, scope_type, is_interim
       FROM memberships WHERE person_id = $1`,
      [req.params.personId]
    );

    const chains = await Promise.all(
      memberships.rows.map(async m => {
        const { rows } = await pool.query(
          `SELECT * FROM fn_rollup_chain($1, $2)`,
          [req.params.personId, m.group_id]
        );
        return { track: m.track, scopeType: m.scope_type,
                 isInterim: m.is_interim, chain: rows };
      })
    );
    res.json(chains);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// QUERY endpoints — Teams Service queries
// -----------------------------------------------

// Who covers a given country?
// GET /api/query/country/:groupId
app.get('/api/query/country/:groupId', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT * FROM v_membership_detail
       WHERE $1 = ANY(coverage_countries)
          OR group_id = $1`,
      [req.params.groupId]
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Who covers a given region?
// GET /api/query/region/:groupId
app.get('/api/query/region/:groupId', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT * FROM v_membership_detail
       WHERE $1 = ANY(coverage_regions)
          OR group_id = $1`,
      [req.params.groupId]
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Who covers a given industry?
// GET /api/query/industry/:groupId
app.get('/api/query/industry/:groupId', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT * FROM v_membership_detail
       WHERE $1 = ANY(coverage_industries)
          OR group_id = $1`,
      [req.params.groupId]
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// People with dual roles
// GET /api/query/dual-roles
app.get('/api/query/dual-roles', async (req, res) => {
  try {
    const { rows } = await pool.query(
      `SELECT p.*, COUNT(m.id) AS membership_count
       FROM persons p
       JOIN memberships m ON p.id = m.person_id
       GROUP BY p.id
       HAVING COUNT(m.id) > 1
       ORDER BY membership_count DESC`
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// START
// -----------------------------------------------
const PORT = process.env.PORT || 3001;
app.listen(PORT, () =>
  console.log(`IBCM API running on http://localhost:${PORT}`)
);
