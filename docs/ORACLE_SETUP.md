# IBCM Demo — Oracle Setup Guide

## Prerequisites

| Tool | Version | Notes |
|------|---------|-------|
| Oracle Database | 12c R2+ | 19c or 21c XE recommended for local dev |
| Oracle Instant Client | 19c+ | Required by oracledb npm package |
| Node.js | 18+ | https://nodejs.org |
| npm | 9+ | Included with Node.js |
| SQL*Plus or SQLcl | any | To run the .sql scripts |

---

## Key differences from PostgreSQL version

| PostgreSQL | Oracle |
|-----------|--------|
| `BOOLEAN` | `NUMBER(1,0)` — use `1`/`0` |
| `TIMESTAMPTZ` | `TIMESTAMP WITH TIME ZONE` |
| `TEXT` | `CLOB` |
| `VARCHAR[]` arrays | `membership_coverage` child table |
| `ARRAY['a','b']` | Individual `INSERT` rows |
| `TRUE` / `FALSE` | `1` / `0` |
| `NOW()` | `SYSTIMESTAMP` |
| Recursive CTE | `CONNECT BY` in PL/SQL pipelined function |
| `pg` npm driver | `oracledb` npm driver |
| Multi-row `VALUES` | Individual `INSERT` statements |

---

## Step 1 — Create the Oracle user/schema

Connect as SYSDBA:
```bash
sqlplus sys/yourpassword@localhost:1521/XEPDB1 as sysdba
```

```sql
CREATE USER ibcm_demo IDENTIFIED BY ibcm_demo
  DEFAULT TABLESPACE users
  TEMPORARY TABLESPACE temp
  QUOTA UNLIMITED ON users;

GRANT CREATE SESSION,
      CREATE TABLE,
      CREATE VIEW,
      CREATE PROCEDURE,
      CREATE PACKAGE,
      CREATE SEQUENCE,
      CREATE INDEX
TO ibcm_demo;

EXIT;
```

---

## Step 2 — Run the schema

```bash
sqlplus ibcm_demo/ibcm_demo@localhost:1521/XEPDB1 @db/001_schema_oracle.sql
```

Or using SQLcl:
```bash
sql ibcm_demo/ibcm_demo@localhost:1521/XEPDB1 @db/001_schema_oracle.sql
```

### Verify schema created:
```sql
SELECT table_name FROM user_tables ORDER BY 1;
-- Should show: GROUPS, LABELS, MEMBERSHIP_COVERAGE, MEMBERSHIPS, PERSONS, ROLES

SELECT object_name, object_type FROM user_objects
WHERE object_type IN ('VIEW','PACKAGE') ORDER BY 1;
-- Should show: PKG_IBCM (PACKAGE + PACKAGE BODY), V_MEMBERSHIP_DETAIL (VIEW)
```

---

## Step 3 — Load seed data

```bash
sqlplus ibcm_demo/ibcm_demo@localhost:1521/XEPDB1 @db/002_seed_oracle.sql
```

### Verify data loaded:
```sql
SELECT COUNT(*) FROM persons;             -- 21
SELECT COUNT(*) FROM groups;              -- 30
SELECT COUNT(*) FROM memberships;         -- 22
SELECT COUNT(*) FROM membership_coverage; -- 37

-- Test roll-up for Jeff Cady:
SELECT * FROM TABLE(pkg_ibcm.fn_rollup_chain('p002','grp-002'));

-- Test who covers India:
SELECT vmd.person_name, vmd.role_name, vmd.group_name
FROM   membership_coverage mc
JOIN   v_membership_detail vmd ON vmd.membership_id = mc.membership_id
WHERE  mc.coverage_type  = 'COUNTRY'
AND    mc.covered_grp_id = 'grp-024';
```

---

## Step 4 — Install Oracle Instant Client

The `oracledb` npm package requires Oracle Instant Client libraries.

### macOS (Apple Silicon or Intel):
```bash
# Download from: https://www.oracle.com/database/technologies/instant-client/macos-intel-x86-downloads.html
# Unzip to ~/oracle-instantclient
export DYLD_LIBRARY_PATH=~/oracle-instantclient:$DYLD_LIBRARY_PATH
```

### Linux:
```bash
# Download RPM or ZIP from Oracle
sudo rpm -i oracle-instantclient-basic-*.rpm
echo /usr/lib/oracle/19.x/client64/lib > /etc/ld.so.conf.d/oracle-instantclient.conf
sudo ldconfig
```

### Windows:
```
Download ZIP from Oracle, unzip to C:\oracle\instantclient
Add C:\oracle\instantclient to PATH environment variable
```

---

## Step 5 — Start the Oracle backend

```bash
cd backend
npm install
```

Add `oracledb` to the dependencies:
```bash
npm install oracledb
```

Set environment variables for your Oracle connection:
```bash
export DB_USER=ibcm_demo
export DB_PASSWORD=ibcm_demo
export DB_CONNECT=localhost:1521/XEPDB1
```

Start the Oracle server:
```bash
node server_oracle.js
```

You should see:
```
IBCM API (Oracle) running on http://localhost:3001
```

---

## Step 6 — Start the frontend

Same as the PostgreSQL setup — no changes needed:
```bash
cd frontend
npm install
npm run dev
```

Open http://localhost:3000

---

## Useful Oracle queries for the demo

### Roll-up chain for any person+group
```sql
SELECT * FROM TABLE(pkg_ibcm.fn_rollup_chain('p002','grp-002'));
-- p002 = Jeff Cady, grp-002 = Americas
```

### All memberships with their coverage
```sql
SELECT
  vmd.person_name,
  vmd.role_name,
  vmd.group_name,
  vmd.scope_type,
  vmd.coverage_regions,
  vmd.coverage_countries,
  vmd.coverage_industries
FROM v_membership_detail vmd
ORDER BY vmd.person_name;
```

### Who has dual roles?
```sql
SELECT p.name, COUNT(m.id) AS roles
FROM persons p
JOIN memberships m ON p.id = m.person_id
GROUP BY p.name
HAVING COUNT(m.id) > 1;
```

### Healthcare coverage across all regions
```sql
SELECT vmd.person_name, vmd.role_name, mc.coverage_type, mc.covered_grp_id
FROM v_membership_detail vmd
JOIN membership_coverage mc ON mc.membership_id = vmd.membership_id
WHERE vmd.group_id = 'grp-032'
ORDER BY mc.coverage_type;
```

### Adding a new person (Oracle syntax)
```sql
INSERT INTO persons (id, name, email, initials)
  VALUES ('p099', 'New Banker', 'new.banker@db.com', 'NB');

INSERT INTO memberships
  (id, person_id, group_id, role_id, track, scope_type, is_primary)
  VALUES ('mem-099','p099','grp-032','role-008','Both','Industry+Country',1);

INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-099-C-1','mem-099','COUNTRY','grp-024');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-099-I-1','mem-099','INDUSTRY','grp-032');

COMMIT;
```

---

## Troubleshooting

**ORA-01017: invalid username/password**
```bash
# Check user exists
sqlplus sys/password@XEPDB1 as sysdba
SELECT username FROM dba_users WHERE username = 'IBCM_DEMO';
```

**DPI-1047: Cannot locate a 64-bit Oracle Client library**
```bash
# Instant Client not found — check your library path
export DYLD_LIBRARY_PATH=/path/to/instantclient:$DYLD_LIBRARY_PATH  # macOS
export LD_LIBRARY_PATH=/path/to/instantclient:$LD_LIBRARY_PATH      # Linux
```

**ORA-00955: name is already used by an existing object**
```bash
# Re-run schema — the DROP block at the top handles cleanup
sqlplus ibcm_demo/ibcm_demo@XEPDB1 @db/001_schema_oracle.sql
```

**Package body failed to compile**
```sql
-- Check errors in SQL*Plus:
SHOW ERRORS PACKAGE BODY PKG_IBCM;
```
