// ============================================================
// IBCM Role & Teams Service — Backend API (Oracle edition)
// Node.js + Express + oracledb
// ============================================================

const express   = require('express');
const cors      = require('cors');
const oracledb  = require('oracledb');

const app = express();
app.use(cors());
app.use(express.json());

// Return plain JS objects instead of oracledb row objects
oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;

// Connection pool — set your Oracle credentials via env vars
async function getPool() {
  return oracledb.createPool({
    user:             process.env.DB_USER         || 'ibcm_demo',
    password:         process.env.DB_PASSWORD     || 'ibcm_demo',
    connectString:    process.env.DB_CONNECT      || 'localhost:1521/XEPDB1',
    poolMin:          2,
    poolMax:          10,
    poolIncrement:    1,
  });
}

async function query(sql, binds = [], opts = {}) {
  let conn;
  try {
    conn = await oracledb.getConnection();
    const result = await conn.execute(sql, binds, { outFormat: oracledb.OUT_FORMAT_OBJECT, ...opts });
    return result.rows || [];
  } finally {
    if (conn) await conn.close();
  }
}

// -----------------------------------------------
// ROLE SERVICE endpoints
// -----------------------------------------------

app.get('/api/roles', async (req, res) => {
  try {
    const rows = await query(`SELECT * FROM roles ORDER BY scope, name`);
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/roles/:id', async (req, res) => {
  try {
    const rows = await query(`SELECT * FROM roles WHERE id = :id`, [req.params.id]);
    if (!rows.length) return res.status(404).json({ error: 'Role not found' });
    res.json(rows[0]);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/labels', async (req, res) => {
  try {
    const rows = await query(`SELECT * FROM labels ORDER BY name`);
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// TEAMS SERVICE — Groups
// -----------------------------------------------

app.get('/api/groups', async (req, res) => {
  try {
    const conditions = ['1=1'];
    const binds      = {};
    if (req.query.type)  { conditions.push(`g.type = :type`);   binds.type  = req.query.type; }
    if (req.query.track) { conditions.push(`g.track = :track`); binds.track = req.query.track; }

    const rows = await query(
      `SELECT g.*, pg.name AS parent_group_name
       FROM groups g
       LEFT JOIN groups pg ON g.parent_group_id = pg.id
       WHERE ${conditions.join(' AND ')}
       ORDER BY g.type, g.name`,
      binds
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/groups/:id', async (req, res) => {
  try {
    const rows = await query(
      `SELECT g.*, pg.name AS parent_group_name
       FROM groups g
       LEFT JOIN groups pg ON g.parent_group_id = pg.id
       WHERE g.id = :id`,
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ error: 'Group not found' });
    res.json(rows[0]);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/groups/:id/members', async (req, res) => {
  try {
    const rows = await query(
      `SELECT * FROM v_membership_detail WHERE group_id = :id`,
      [req.params.id]
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// TEAMS SERVICE — Persons
// -----------------------------------------------

app.get('/api/persons', async (req, res) => {
  try {
    const rows = await query(`SELECT * FROM persons ORDER BY name`);
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

app.get('/api/persons/:id', async (req, res) => {
  try {
    const personRows = await query(
      `SELECT * FROM persons WHERE id = :id`, [req.params.id]
    );
    if (!personRows.length) return res.status(404).json({ error: 'Person not found' });

    const memberships = await query(
      `SELECT * FROM v_membership_detail
       WHERE person_id = :id ORDER BY is_primary DESC`,
      [req.params.id]
    );
    res.json({ ...personRows[0], memberships });
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// TEAMS SERVICE — Memberships
// -----------------------------------------------

app.get('/api/memberships', async (req, res) => {
  try {
    const conditions = ['1=1'];
    const binds      = {};

    if (req.query.personId)  {
      conditions.push(`person_id = :personId`);
      binds.personId = req.query.personId;
    }
    if (req.query.groupId) {
      conditions.push(`group_id = :groupId`);
      binds.groupId = req.query.groupId;
    }
    if (req.query.track) {
      conditions.push(`track = :track`);
      binds.track = req.query.track;
    }
    if (req.query.scopeType) {
      conditions.push(`scope_type = :scopeType`);
      binds.scopeType = req.query.scopeType;
    }

    // Coverage filters — use membership_coverage join
    let coverageJoin = '';
    if (req.query.coverageCountry) {
      coverageJoin = `JOIN membership_coverage mc_c ON mc_c.membership_id = membership_id
                      AND mc_c.coverage_type = 'COUNTRY'
                      AND mc_c.covered_grp_id = :coverageCountry`;
      binds.coverageCountry = req.query.coverageCountry;
    }
    if (req.query.coverageRegion) {
      coverageJoin += ` JOIN membership_coverage mc_r ON mc_r.membership_id = membership_id
                        AND mc_r.coverage_type = 'REGION'
                        AND mc_r.covered_grp_id = :coverageRegion`;
      binds.coverageRegion = req.query.coverageRegion;
    }
    if (req.query.coverageIndustry) {
      coverageJoin += ` JOIN membership_coverage mc_i ON mc_i.membership_id = membership_id
                        AND mc_i.coverage_type = 'INDUSTRY'
                        AND mc_i.covered_grp_id = :coverageIndustry`;
      binds.coverageIndustry = req.query.coverageIndustry;
    }

    const rows = await query(
      `SELECT * FROM v_membership_detail ${coverageJoin}
       WHERE ${conditions.join(' AND ')}
       ORDER BY is_primary DESC`,
      binds
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// ROLL-UP endpoints
// -----------------------------------------------

app.get('/api/rollup/:personId/:groupId', async (req, res) => {
  try {
    const rows = await query(
      `SELECT * FROM TABLE(pkg_ibcm.fn_rollup_chain(:personId, :groupId))`,
      { personId: req.params.personId, groupId: req.params.groupId }
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Full roll-up for a person across all their memberships
app.get('/api/rollup/:personId', async (req, res) => {
  try {
    const memberships = await query(
      `SELECT group_id, track, scope_type, is_interim
       FROM memberships WHERE person_id = :personId`,
      [req.params.personId]
    );

    const chains = await Promise.all(
      memberships.map(async m => {
        const rows = await query(
          `SELECT * FROM TABLE(pkg_ibcm.fn_rollup_chain(:personId, :groupId))`,
          { personId: req.params.personId, groupId: m.GROUP_ID }
        );
        return {
          track:      m.TRACK,
          scopeType:  m.SCOPE_TYPE,
          isInterim:  m.IS_INTERIM === 1,
          chain:      rows,
        };
      })
    );
    res.json(chains);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// -----------------------------------------------
// QUERY endpoints
// -----------------------------------------------

// Who covers a country?
app.get('/api/query/country/:groupId', async (req, res) => {
  try {
    const rows = await query(
      `SELECT DISTINCT vmd.*
       FROM v_membership_detail vmd
       LEFT JOIN membership_coverage mc ON mc.membership_id = vmd.membership_id
         AND mc.coverage_type = 'COUNTRY'
         AND mc.covered_grp_id = :groupId
       WHERE vmd.group_id = :groupId OR mc.covered_grp_id IS NOT NULL`,
      { groupId: req.params.groupId }
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Who covers a region?
app.get('/api/query/region/:groupId', async (req, res) => {
  try {
    const rows = await query(
      `SELECT DISTINCT vmd.*
       FROM v_membership_detail vmd
       LEFT JOIN membership_coverage mc ON mc.membership_id = vmd.membership_id
         AND mc.coverage_type = 'REGION'
         AND mc.covered_grp_id = :groupId
       WHERE vmd.group_id = :groupId OR mc.covered_grp_id IS NOT NULL`,
      { groupId: req.params.groupId }
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Who covers an industry?
app.get('/api/query/industry/:groupId', async (req, res) => {
  try {
    const rows = await query(
      `SELECT DISTINCT vmd.*
       FROM v_membership_detail vmd
       LEFT JOIN membership_coverage mc ON mc.membership_id = vmd.membership_id
         AND mc.coverage_type = 'INDUSTRY'
         AND mc.covered_grp_id = :groupId
       WHERE vmd.group_id = :groupId OR mc.covered_grp_id IS NOT NULL`,
      { groupId: req.params.groupId }
    );
    res.json(rows);
  } catch (e) { res.status(500).json({ error: e.message }); }
});

// Dual role holders
app.get('/api/query/dual-roles', async (req, res) => {
  try {
    const rows = await query(
      `SELECT p.*, COUNT(m.id) AS membership_count
       FROM persons p
       JOIN memberships m ON p.id = m.person_id
       GROUP BY p.id, p.name, p.email, p.initials, p.created_at, p.updated_at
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

getPool()
  .then(() => {
    app.listen(PORT, () =>
      console.log(`IBCM API (Oracle) running on http://localhost:${PORT}`)
    );
  })
  .catch(err => {
    console.error('Failed to create Oracle connection pool:', err);
    process.exit(1);
  });
