# IBCM Role & Teams Service — Demo Setup Guide

## What you get
- **PostgreSQL database** with full schema (roles, groups, persons, memberships)
- **Node.js REST API** (Role Service + Teams Service endpoints)
- **React frontend** with 4 interactive tabs (same as the Claude demo)

---

## Prerequisites

Install these first if not already present:

| Tool | Version | Install |
|------|---------|---------|
| Node.js | 18+ | https://nodejs.org |
| PostgreSQL | 14+ | https://postgresql.org |
| npm | 9+ | comes with Node.js |

---

## Step 1 — Set up the database

### 1a. Create the database
```bash
psql -U postgres
```
```sql
CREATE DATABASE ibcm_demo;
\q
```

### 1b. Run the schema script
```bash
psql -U postgres -d ibcm_demo -f db/001_schema.sql
```

### 1c. Load the seed data
```bash
psql -U postgres -d ibcm_demo -f db/002_seed.sql
```

### 1d. Verify the data loaded
```bash
psql -U postgres -d ibcm_demo
```
```sql
SELECT count(*) FROM persons;       -- should be 21
SELECT count(*) FROM groups;        -- should be 30
SELECT count(*) FROM memberships;   -- should be 22

-- Test roll-up for Jeff Cady:
SELECT * FROM fn_rollup_chain('p002', 'grp-002');
\q
```

---

## Step 2 — Start the backend API

### 2a. Install dependencies
```bash
cd backend
npm install
```

### 2b. Set database connection (if not using default)
```bash
# Default connection string: postgresql://localhost:5432/ibcm_demo
# Override with env variable if needed:
export DATABASE_URL="postgresql://youruser:yourpassword@localhost:5432/ibcm_demo"
```

### 2c. Start the server
```bash
npm start
# or for development with auto-reload:
npm run dev
```

You should see:
```
IBCM API running on http://localhost:3001
```

### 2d. Test the API
Open your browser or use curl:

```bash
# All persons
curl http://localhost:3001/api/persons

# Jeff Cady detail
curl http://localhost:3001/api/persons/p002

# Jeff Cady full roll-up
curl http://localhost:3001/api/rollup/p002

# Who covers India?
curl http://localhost:3001/api/query/country/grp-024

# Healthcare team?
curl http://localhost:3001/api/query/industry/grp-032

# Dual role holders
curl http://localhost:3001/api/query/dual-roles
```

---

## Step 3 — Start the frontend

Open a **new terminal**:

```bash
cd frontend
npm install
npm run dev
```

You should see:
```
  VITE v5.x.x  ready in 300ms
  ➜  Local:   http://localhost:3000/
```

Open http://localhost:3000 in your browser.

---

## Project structure

```
ibcm-demo/
├── db/
│   ├── 001_schema.sql      ← Tables, indexes, views, roll-up function
│   └── 002_seed.sql        ← All IBCM people, groups, roles, memberships
│
├── backend/
│   ├── server.js           ← Express API (Role Service + Teams Service)
│   └── package.json
│
├── frontend/
│   ├── index.html
│   ├── vite.config.js      ← Proxies /api → localhost:3001
│   ├── package.json
│   └── src/
│       ├── main.jsx
│       └── App.jsx         ← Full React app (4 tabs)
│
└── README.md               ← This file
```

---

## API reference

### Role Service
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/roles | All roles |
| GET | /api/roles/:id | Single role |
| GET | /api/labels | All labels |

### Teams Service — Groups
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/groups | All groups (filter: ?type= &track=) |
| GET | /api/groups/:id | Single group |
| GET | /api/groups/:id/members | All members of a group |

### Teams Service — Persons
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/persons | All persons |
| GET | /api/persons/:id | Person + all memberships |

### Teams Service — Memberships
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/memberships | Filter by: personId, groupId, track, scopeType, coverageCountry, coverageRegion, coverageIndustry |

### Roll-up
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/rollup/:personId | All roll-up chains for a person |
| GET | /api/rollup/:personId/:groupId | Roll-up from a specific group |

### Queries
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/query/country/:groupId | Who covers this country? |
| GET | /api/query/region/:groupId | Who covers this region? |
| GET | /api/query/industry/:groupId | Who covers this industry? |
| GET | /api/query/dual-roles | People with more than one membership |

---

## Group IDs reference

### Regions
| ID | Name |
|----|------|
| grp-001 | GLOBAL (root) |
| grp-002 | Americas |
| grp-003 | EMEA excl. DACH |
| grp-004 | DACH |
| grp-005 | Asia Pacific |

### Countries (APAC)
| ID | Name |
|----|------|
| grp-019 | ANZ |
| grp-020 | SE Asia |
| grp-021 | Japan |
| grp-022 | Korea |
| grp-023 | Greater China |
| grp-024 | India |

### Industries
| ID | Name |
|----|------|
| grp-030 | FIG |
| grp-031 | Consumer |
| grp-032 | Healthcare |
| grp-033 | Industrials, Infra & Utilities |
| grp-034 | REGLL |
| grp-035 | TMT |
| grp-036 | PSFG |

---

## Adding new people

To add a new banker to the database:

```sql
-- 1. Add person
INSERT INTO persons (id, name, email, initials)
VALUES ('p099', 'New Banker', 'new.banker@db.com', 'NB');

-- 2. Add membership (example: Healthcare Germany country+industry head)
INSERT INTO memberships
  (id, person_id, group_id, role_id, track, scope_type,
   is_primary, coverage_countries, coverage_industries)
VALUES
  ('mem-099', 'p099', 'grp-032', 'role-008', 'Both', 'Industry+Country',
   TRUE, ARRAY['grp-013'], ARRAY['grp-032']);
```

---

## Troubleshooting

**Cannot connect to database**
```bash
# Check PostgreSQL is running
pg_ctl status -D /usr/local/var/postgresql@14
# or
brew services list | grep postgresql
```

**Port 3001 already in use**
```bash
PORT=3002 npm start
# then update frontend/vite.config.js proxy target to :3002
```

**CORS errors in browser**
The backend has CORS enabled by default for all origins.
For production, restrict to your domain in server.js:
```js
app.use(cors({ origin: 'https://your-domain.com' }));
```
