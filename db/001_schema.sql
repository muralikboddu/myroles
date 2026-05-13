-- ============================================================
-- IBCM Role & Teams Service — Database Schema
-- Compatible: PostgreSQL 14+
-- ============================================================

-- Role Service Tables
-- ============================================================

CREATE TABLE roles (
  id          VARCHAR(50) PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  scope       VARCHAR(50)  NOT NULL CHECK (scope IN ('Global','Regional','Country','Local')),
  track       VARCHAR(50)  NOT NULL CHECK (track IN ('Geography','Industry','Product','Both')),
  is_interim  BOOLEAN      NOT NULL DEFAULT FALSE,
  scope_type  VARCHAR(50)  CHECK (scope_type IN (
                'Global','Regional','Country',
                'Industry+Global','Industry+Region','Industry+Country'
              )),
  description TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE labels (
  id          VARCHAR(50) PRIMARY KEY,
  name        VARCHAR(100) NOT NULL,
  track       VARCHAR(50)  NOT NULL CHECK (track IN ('Geography','Industry','Product','Both')),
  description TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Teams Service Tables
-- ============================================================

CREATE TABLE groups (
  id              VARCHAR(50) PRIMARY KEY,
  name            VARCHAR(150) NOT NULL,
  type            VARCHAR(50)  NOT NULL CHECK (type IN ('Root','Region','Country','Industry','Product')),
  track           VARCHAR(50)  NOT NULL CHECK (track IN ('Geography','Industry','Product','Both')),
  label_id        VARCHAR(50)  REFERENCES labels(id),
  parent_group_id VARCHAR(50)  REFERENCES groups(id),
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_groups_parent ON groups(parent_group_id);
CREATE INDEX idx_groups_type   ON groups(type);
CREATE INDEX idx_groups_track  ON groups(track);

CREATE TABLE persons (
  id         VARCHAR(50) PRIMARY KEY,
  name       VARCHAR(150) NOT NULL,
  email      VARCHAR(200) UNIQUE,
  initials   VARCHAR(5),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE memberships (
  id                   VARCHAR(50) PRIMARY KEY,
  person_id            VARCHAR(50)  NOT NULL REFERENCES persons(id),
  group_id             VARCHAR(50)  NOT NULL REFERENCES groups(id),
  role_id              VARCHAR(50)  NOT NULL REFERENCES roles(id),
  track                VARCHAR(50)  NOT NULL CHECK (track IN ('Geography','Industry','Product','Both')),
  scope_type           VARCHAR(50)  CHECK (scope_type IN (
                         'Global','Regional','Country',
                         'Industry+Global','Industry+Region','Industry+Country'
                       )),
  is_primary           BOOLEAN      NOT NULL DEFAULT TRUE,
  is_interim           BOOLEAN      NOT NULL DEFAULT FALSE,
  is_future            BOOLEAN      NOT NULL DEFAULT FALSE,
  coverage_regions     VARCHAR(50)[], -- array of group_ids
  coverage_countries   VARCHAR(50)[], -- array of group_ids
  coverage_industries  VARCHAR(50)[], -- array of group_ids
  valid_from           DATE,
  valid_to             DATE,
  created_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  updated_at           TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_memberships_person   ON memberships(person_id);
CREATE INDEX idx_memberships_group    ON memberships(group_id);
CREATE INDEX idx_memberships_role     ON memberships(role_id);
CREATE INDEX idx_memberships_track    ON memberships(track);
CREATE INDEX idx_memberships_scope    ON memberships(scope_type);

-- Useful view: full membership detail
CREATE VIEW v_membership_detail AS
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
  m.coverage_regions,
  m.coverage_countries,
  m.coverage_industries
FROM memberships m
JOIN persons  p  ON m.person_id = p.id
JOIN groups   g  ON m.group_id  = g.id
JOIN roles    r  ON m.role_id   = r.id
LEFT JOIN groups pg ON g.parent_group_id = pg.id;

-- Recursive roll-up function
CREATE OR REPLACE FUNCTION fn_rollup_chain(p_person_id VARCHAR, p_group_id VARCHAR)
RETURNS TABLE (
  depth        INT,
  person_name  VARCHAR,
  role_name    VARCHAR,
  group_name   VARCHAR,
  scope_type   VARCHAR,
  track        VARCHAR
) AS $$
WITH RECURSIVE chain AS (
  -- Base: start from the given group
  SELECT
    0 AS depth,
    m.person_id,
    m.role_id,
    g.id AS group_id,
    g.parent_group_id,
    m.scope_type,
    m.track
  FROM memberships m
  JOIN groups g ON m.group_id = g.id
  WHERE m.person_id = p_person_id
    AND m.group_id  = p_group_id
    AND m.is_primary = TRUE

  UNION ALL

  -- Recurse: walk up to parent group and find its head
  SELECT
    c.depth + 1,
    m.person_id,
    m.role_id,
    g.id,
    g.parent_group_id,
    m.scope_type,
    m.track
  FROM chain c
  JOIN groups g ON g.id = c.parent_group_id
  JOIN memberships m ON m.group_id = g.id AND m.is_primary = TRUE
  WHERE c.parent_group_id IS NOT NULL
)
SELECT
  c.depth,
  p.name,
  r.name,
  g.name,
  c.scope_type,
  c.track
FROM chain c
JOIN persons p ON c.person_id = p.id
JOIN roles   r ON c.role_id   = r.id
JOIN groups  g ON c.group_id  = g.id
ORDER BY c.depth;
$$ LANGUAGE SQL;
