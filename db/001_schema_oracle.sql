-- ============================================================
-- IBCM Role & Teams Service — Oracle Schema
-- Compatible: Oracle 12c Release 2+ (19c recommended)
-- ============================================================
-- Key differences from PostgreSQL version:
--   BOOLEAN        → NUMBER(1,0) CHECK (col IN (0,1))
--   TIMESTAMPTZ    → TIMESTAMP WITH TIME ZONE
--   TEXT           → CLOB
--   VARCHAR arrays → child lookup tables (membership_coverage)
--   SERIAL/SEQUENCE→ not needed (VARCHAR PKs used)
--   TRUE/FALSE     → 1/0
--   NOW()          → SYSTIMESTAMP
-- ============================================================

-- Clean up if re-running (reverse dependency order)
BEGIN
  FOR t IN (SELECT table_name FROM user_tables
            WHERE table_name IN (
              'MEMBERSHIP_COVERAGE','MEMBERSHIPS','PERSONS',
              'GROUPS','LABELS','ROLES'
            )) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS';
  END LOOP;
END;
/

BEGIN
  FOR v IN (SELECT view_name FROM user_views
            WHERE view_name = 'V_MEMBERSHIP_DETAIL') LOOP
    EXECUTE IMMEDIATE 'DROP VIEW ' || v.view_name;
  END LOOP;
END;
/

BEGIN
  FOR p IN (SELECT object_name FROM user_objects
            WHERE object_type = 'PACKAGE'
            AND object_name = 'PKG_IBCM') LOOP
    EXECUTE IMMEDIATE 'DROP PACKAGE ' || p.object_name;
  END LOOP;
END;
/

-- ============================================================
-- ROLE SERVICE TABLES
-- ============================================================

CREATE TABLE roles (
  id          VARCHAR2(50)  NOT NULL,
  name        VARCHAR2(100) NOT NULL,
  scope       VARCHAR2(50)  NOT NULL,
  track       VARCHAR2(50)  NOT NULL,
  is_interim  NUMBER(1,0)   DEFAULT 0 NOT NULL,
  scope_type  VARCHAR2(50),
  description CLOB,
  created_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  updated_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  --
  CONSTRAINT pk_roles PRIMARY KEY (id),
  CONSTRAINT chk_roles_scope CHECK (scope IN ('Global','Regional','Country','Local')),
  CONSTRAINT chk_roles_track CHECK (track IN ('Geography','Industry','Product','Both')),
  CONSTRAINT chk_roles_interim CHECK (is_interim IN (0,1)),
  CONSTRAINT chk_roles_scope_type CHECK (scope_type IN (
    'Global','Regional','Country',
    'Industry+Global','Industry+Region','Industry+Country'
  ))
);

CREATE TABLE labels (
  id          VARCHAR2(50)  NOT NULL,
  name        VARCHAR2(100) NOT NULL,
  track       VARCHAR2(50)  NOT NULL,
  description CLOB,
  created_at  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  --
  CONSTRAINT pk_labels PRIMARY KEY (id),
  CONSTRAINT chk_labels_track CHECK (track IN ('Geography','Industry','Product','Both'))
);

-- ============================================================
-- TEAMS SERVICE TABLES
-- ============================================================

CREATE TABLE groups (
  id              VARCHAR2(50)  NOT NULL,
  name            VARCHAR2(150) NOT NULL,
  type            VARCHAR2(50)  NOT NULL,
  track           VARCHAR2(50)  NOT NULL,
  label_id        VARCHAR2(50),
  parent_group_id VARCHAR2(50),
  created_at      TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  updated_at      TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  --
  CONSTRAINT pk_groups PRIMARY KEY (id),
  CONSTRAINT fk_groups_label  FOREIGN KEY (label_id)        REFERENCES labels(id),
  CONSTRAINT fk_groups_parent FOREIGN KEY (parent_group_id) REFERENCES groups(id),
  CONSTRAINT chk_groups_type  CHECK (type  IN ('Root','Region','Country','Industry','Product')),
  CONSTRAINT chk_groups_track CHECK (track IN ('Geography','Industry','Product','Both'))
);

CREATE INDEX idx_groups_parent ON groups(parent_group_id);
CREATE INDEX idx_groups_type   ON groups(type);
CREATE INDEX idx_groups_track  ON groups(track);

CREATE TABLE persons (
  id         VARCHAR2(50)  NOT NULL,
  name       VARCHAR2(150) NOT NULL,
  email      VARCHAR2(200),
  initials   VARCHAR2(5),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  --
  CONSTRAINT pk_persons       PRIMARY KEY (id),
  CONSTRAINT uq_persons_email UNIQUE (email)
);

CREATE TABLE memberships (
  id         VARCHAR2(50) NOT NULL,
  person_id  VARCHAR2(50) NOT NULL,
  group_id   VARCHAR2(50) NOT NULL,
  role_id    VARCHAR2(50) NOT NULL,
  track      VARCHAR2(50) NOT NULL,
  scope_type VARCHAR2(50),
  is_primary NUMBER(1,0)  DEFAULT 1 NOT NULL,
  is_interim NUMBER(1,0)  DEFAULT 0 NOT NULL,
  is_future  NUMBER(1,0)  DEFAULT 0 NOT NULL,
  valid_from DATE,
  valid_to   DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  --
  CONSTRAINT pk_memberships      PRIMARY KEY (id),
  CONSTRAINT fk_mem_person       FOREIGN KEY (person_id) REFERENCES persons(id),
  CONSTRAINT fk_mem_group        FOREIGN KEY (group_id)  REFERENCES groups(id),
  CONSTRAINT fk_mem_role         FOREIGN KEY (role_id)   REFERENCES roles(id),
  CONSTRAINT chk_mem_track       CHECK (track IN ('Geography','Industry','Product','Both')),
  CONSTRAINT chk_mem_scope_type  CHECK (scope_type IN (
    'Global','Regional','Country',
    'Industry+Global','Industry+Region','Industry+Country'
  )),
  CONSTRAINT chk_mem_primary     CHECK (is_primary IN (0,1)),
  CONSTRAINT chk_mem_interim     CHECK (is_interim IN (0,1)),
  CONSTRAINT chk_mem_future      CHECK (is_future  IN (0,1))
);

CREATE INDEX idx_mem_person    ON memberships(person_id);
CREATE INDEX idx_mem_group     ON memberships(group_id);
CREATE INDEX idx_mem_role      ON memberships(role_id);
CREATE INDEX idx_mem_track     ON memberships(track);
CREATE INDEX idx_mem_scope     ON memberships(scope_type);

-- ============================================================
-- MEMBERSHIP_COVERAGE
-- Replaces PostgreSQL arrays (coverage_regions, coverage_countries,
-- coverage_industries). One row per covered group per membership.
-- coverage_type: 'REGION' | 'COUNTRY' | 'INDUSTRY'
-- ============================================================

CREATE TABLE membership_coverage (
  id             VARCHAR2(50)  NOT NULL,
  membership_id  VARCHAR2(50)  NOT NULL,
  coverage_type  VARCHAR2(20)  NOT NULL,
  covered_grp_id VARCHAR2(50)  NOT NULL,
  --
  CONSTRAINT pk_mem_coverage       PRIMARY KEY (id),
  CONSTRAINT fk_mc_membership      FOREIGN KEY (membership_id)  REFERENCES memberships(id),
  CONSTRAINT fk_mc_covered_grp     FOREIGN KEY (covered_grp_id) REFERENCES groups(id),
  CONSTRAINT chk_mc_coverage_type  CHECK (coverage_type IN ('REGION','COUNTRY','INDUSTRY')),
  CONSTRAINT uq_mc_unique          UNIQUE (membership_id, coverage_type, covered_grp_id)
);

CREATE INDEX idx_mc_membership  ON membership_coverage(membership_id);
CREATE INDEX idx_mc_type        ON membership_coverage(coverage_type);
CREATE INDEX idx_mc_covered_grp ON membership_coverage(covered_grp_id);

-- ============================================================
-- VIEW: v_membership_detail
-- Full denormalised view used by the API
-- Coverage columns aggregated as pipe-delimited strings
-- ============================================================

CREATE OR REPLACE VIEW v_membership_detail AS
SELECT
  m.id                  AS membership_id,
  p.id                  AS person_id,
  p.name                AS person_name,
  p.email               AS person_email,
  p.initials,
  g.id                  AS group_id,
  g.name                AS group_name,
  g.type                AS group_type,
  g.parent_group_id,
  pg.name               AS parent_group_name,
  r.id                  AS role_id,
  r.name                AS role_name,
  r.scope               AS role_scope,
  m.track,
  m.scope_type,
  m.is_primary,
  m.is_interim,
  m.is_future,
  -- Aggregate coverage as pipe-delimited group IDs
  (SELECT LISTAGG(mc.covered_grp_id, '|')
           WITHIN GROUP (ORDER BY mc.covered_grp_id)
   FROM membership_coverage mc
   WHERE mc.membership_id = m.id
   AND   mc.coverage_type = 'REGION')    AS coverage_regions,
  (SELECT LISTAGG(mc.covered_grp_id, '|')
           WITHIN GROUP (ORDER BY mc.covered_grp_id)
   FROM membership_coverage mc
   WHERE mc.membership_id = m.id
   AND   mc.coverage_type = 'COUNTRY')   AS coverage_countries,
  (SELECT LISTAGG(mc.covered_grp_id, '|')
           WITHIN GROUP (ORDER BY mc.covered_grp_id)
   FROM membership_coverage mc
   WHERE mc.membership_id = m.id
   AND   mc.coverage_type = 'INDUSTRY')  AS coverage_industries
FROM memberships m
JOIN persons  p  ON m.person_id        = p.id
JOIN groups   g  ON m.group_id         = g.id
JOIN roles    r  ON m.role_id          = r.id
LEFT JOIN groups pg ON g.parent_group_id = pg.id;

-- ============================================================
-- PACKAGE: PKG_IBCM
-- Contains the recursive roll-up chain function
-- Uses Oracle CONNECT BY instead of PostgreSQL recursive CTE
-- ============================================================

CREATE OR REPLACE PACKAGE pkg_ibcm AS

  TYPE t_rollup_row IS RECORD (
    depth       NUMBER,
    person_name VARCHAR2(150),
    role_name   VARCHAR2(100),
    group_name  VARCHAR2(150),
    scope_type  VARCHAR2(50),
    track       VARCHAR2(50)
  );

  TYPE t_rollup_tab IS TABLE OF t_rollup_row;

  FUNCTION fn_rollup_chain (
    p_person_id IN VARCHAR2,
    p_group_id  IN VARCHAR2
  ) RETURN t_rollup_tab PIPELINED;

END pkg_ibcm;
/

CREATE OR REPLACE PACKAGE BODY pkg_ibcm AS

  FUNCTION fn_rollup_chain (
    p_person_id IN VARCHAR2,
    p_group_id  IN VARCHAR2
  ) RETURN t_rollup_tab PIPELINED
  IS
    v_row     t_rollup_row;
    v_depth   NUMBER := 0;

    -- Walk up the group hierarchy using CONNECT BY
    CURSOR c_chain IS
      WITH grp_hierarchy AS (
        SELECT
          g.id          AS group_id,
          g.name        AS group_name,
          g.parent_group_id,
          LEVEL - 1     AS depth
        FROM groups g
        START WITH g.id = p_group_id
        CONNECT BY PRIOR g.parent_group_id = g.id
      )
      SELECT
        gh.depth,
        p.name          AS person_name,
        r.name          AS role_name,
        gh.group_name,
        m.scope_type,
        m.track
      FROM grp_hierarchy gh
      JOIN memberships m ON m.group_id  = gh.group_id
                        AND m.is_primary = 1
      JOIN persons     p ON p.id         = m.person_id
      JOIN roles       r ON r.id         = m.role_id
      ORDER BY gh.depth;

  BEGIN
    FOR rec IN c_chain LOOP
      v_row.depth       := rec.depth;
      v_row.person_name := rec.person_name;
      v_row.role_name   := rec.role_name;
      v_row.group_name  := rec.group_name;
      v_row.scope_type  := rec.scope_type;
      v_row.track       := rec.track;
      PIPE ROW(v_row);
    END LOOP;
    RETURN;
  END fn_rollup_chain;

END pkg_ibcm;
/

-- Usage example:
-- SELECT * FROM TABLE(pkg_ibcm.fn_rollup_chain('p002', 'grp-002'));

COMMIT;
