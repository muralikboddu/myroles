-- ============================================================
-- IBCM Role & Teams Service — Seed Data
-- Run after 001_schema.sql
-- ============================================================

-- -----------------------------------------------
-- LABELS (Role Service)
-- -----------------------------------------------
INSERT INTO labels (id, name, track, description) VALUES
  ('lbl-geo',  'Geography', 'Geography', 'Geographic coverage label'),
  ('lbl-ind',  'Industry',  'Industry',  'Industry coverage group label'),
  ('lbl-prod', 'Product',   'Product',   'Capital markets product label'),
  ('lbl-both', 'Both',      'Both',      'Dual track label');

-- -----------------------------------------------
-- ROLES (Role Service)
-- -----------------------------------------------
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description) VALUES
  ('role-001', 'Global Head',            'Global',   'Both',      FALSE, 'Global',            'Global head of IBCM'),
  ('role-002', 'Regional Head',          'Regional', 'Geography', FALSE, 'Regional',          'Head of a geographic region'),
  ('role-003', 'Country Head',           'Country',  'Geography', FALSE, 'Country',           'Head of a country coverage group'),
  ('role-004', 'Industry Head',          'Global',   'Industry',  FALSE, 'Industry+Global',   'Global head of an industry coverage group'),
  ('role-005', 'Industry Head (Interim)','Global',   'Industry',  TRUE,  'Industry+Global',   'Interim global head of an industry coverage group'),
  ('role-006', 'Co-Head Industry',       'Global',   'Industry',  FALSE, 'Industry+Global',   'Co-head of an industry coverage group'),
  ('role-007', 'Product Head',           'Global',   'Product',   FALSE, 'Global',            'Global head of a capital markets product'),
  ('role-008', 'Industry+Country Head',  'Country',  'Both',      FALSE, 'Industry+Country',  'Head of an industry within a specific country');

-- -----------------------------------------------
-- GROUPS (Teams Service) — Geography
-- -----------------------------------------------
INSERT INTO groups (id, name, type, track, label_id, parent_group_id) VALUES
  ('grp-001', 'GLOBAL',              'Root',    'Both',      'lbl-both', NULL),
  -- Regions
  ('grp-002', 'Americas',            'Region',  'Geography', 'lbl-geo',  'grp-001'),
  ('grp-003', 'EMEA excl. DACH',     'Region',  'Geography', 'lbl-geo',  'grp-001'),
  ('grp-004', 'DACH',                'Region',  'Geography', 'lbl-geo',  'grp-001'),
  ('grp-005', 'Asia Pacific',        'Region',  'Geography', 'lbl-geo',  'grp-001'),
  -- Countries: EMEA
  ('grp-011', 'France',              'Country', 'Geography', 'lbl-geo',  'grp-003'),
  ('grp-012', 'Italy',               'Country', 'Geography', 'lbl-geo',  'grp-003'),
  ('grp-013', 'Iberia',              'Country', 'Geography', 'lbl-geo',  'grp-003'),
  ('grp-014', 'Benelux',             'Country', 'Geography', 'lbl-geo',  'grp-003'),
  ('grp-015', 'Nordics',             'Country', 'Geography', 'lbl-geo',  'grp-003'),
  ('grp-016', 'Israel',              'Country', 'Geography', 'lbl-geo',  'grp-003'),
  ('grp-017', 'CEEMEA',              'Country', 'Geography', 'lbl-geo',  'grp-003'),
  -- Countries: Americas
  ('grp-018', 'Latin America',       'Country', 'Geography', 'lbl-geo',  'grp-002'),
  -- Countries: APAC
  ('grp-019', 'ANZ',                 'Country', 'Geography', 'lbl-geo',  'grp-005'),
  ('grp-020', 'SE Asia',             'Country', 'Geography', 'lbl-geo',  'grp-005'),
  ('grp-021', 'Japan',               'Country', 'Geography', 'lbl-geo',  'grp-005'),
  ('grp-022', 'Korea',               'Country', 'Geography', 'lbl-geo',  'grp-005'),
  ('grp-023', 'Greater China',       'Country', 'Geography', 'lbl-geo',  'grp-005'),
  ('grp-024', 'India',               'Country', 'Geography', 'lbl-geo',  'grp-005');

-- Groups — Industry
INSERT INTO groups (id, name, type, track, label_id, parent_group_id) VALUES
  ('grp-030', 'FIG',                            'Industry', 'Industry', 'lbl-ind', 'grp-001'),
  ('grp-031', 'Consumer',                       'Industry', 'Industry', 'lbl-ind', 'grp-001'),
  ('grp-032', 'Healthcare',                     'Industry', 'Industry', 'lbl-ind', 'grp-001'),
  ('grp-033', 'Industrials, Infra & Utilities', 'Industry', 'Industry', 'lbl-ind', 'grp-001'),
  ('grp-034', 'REGLL',                          'Industry', 'Industry', 'lbl-ind', 'grp-001'),
  ('grp-035', 'TMT',                            'Industry', 'Industry', 'lbl-ind', 'grp-001'),
  ('grp-036', 'PSFG',                           'Industry', 'Industry', 'lbl-ind', 'grp-001');

-- Groups — Product
INSERT INTO groups (id, name, type, track, label_id, parent_group_id) VALUES
  ('grp-040', 'M&A',                    'Product', 'Product', 'lbl-prod', 'grp-001'),
  ('grp-041', 'Capital Markets - Debt', 'Product', 'Product', 'lbl-prod', 'grp-001'),
  ('grp-042', 'Capital Markets - Equity','Product','Product', 'lbl-prod', 'grp-001');

-- -----------------------------------------------
-- PERSONS
-- -----------------------------------------------
INSERT INTO persons (id, name, email, initials) VALUES
  ('p001', 'Alison Harding-Jones',  'alison.harding-jones@db.com',  'AH'),
  ('p002', 'Jeff Cady',             'jeff.cady@db.com',             'JC'),
  ('p003', 'Pierpaolo Di Stefano',  'pierpaolo.distefano@db.com',   'PD'),
  ('p004', 'Berthold Fuerst',       'berthold.fuerst@db.com',       'BF'),
  ('p005', 'Joe Lai',               'joe.lai@db.com',               'JL'),
  ('p006', 'Andrew Callaway',       'andrew.callaway@db.com',       'AC'),
  ('p007', 'Marie-Soazic Geffroy',  'marie.geffroy@db.com',         'MG'),
  ('p008', 'Basile Benoit',         'basile.benoit@db.com',         'BB'),
  ('p009', 'Sanjay Agarwal',        'sanjay.agarwal@db.com',        'SA'),
  ('p010', 'Sam Kim',               'sam.kim@db.com',               'SK'),
  ('p011', 'Marc Fratepietro',      'marc.fratepietro@db.com',      'MF'),
  ('p012', 'Tom Swerling',          'tom.swerling@db.com',          'TS'),
  ('p013', 'Sreenivasan Iyer',      'sreenivasan.iyer@db.com',      'SI'),
  ('p014', 'Emma-Jane Newton',      'emma.newton@db.com',           'EN'),
  ('p015', 'Rui Wang',              'rui.wang@db.com',              'RW'),
  ('p016', 'Emmanuel Hasbanian',    'emmanuel.hasbanian@db.com',    'EH'),
  ('p017', 'Javier Vargas',         'javier.vargas@db.com',         'JV'),
  ('p018', 'Kenji Kuromi',          'kenji.kuromi@db.com',          'KK'),
  ('p019', 'Jae Huh',               'jae.huh@db.com',               'JH'),
  ('p020', 'Freya van Oorsouw',     'freya.vanoorsouw@db.com',      'FO'),
  ('p021', 'Future HC India Head',  NULL,                           'FH');

-- -----------------------------------------------
-- MEMBERSHIPS
-- -----------------------------------------------
INSERT INTO memberships
  (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future,
   coverage_regions, coverage_countries, coverage_industries)
VALUES
-- Alison: Global Head
('mem-001', 'p001', 'grp-001', 'role-001', 'Both', 'Global', TRUE, FALSE, FALSE,
  NULL, NULL, NULL),

-- Jeff Cady: Americas Regional Head (primary)
('mem-002', 'p002', 'grp-002', 'role-002', 'Geography', 'Regional', TRUE, FALSE, FALSE,
  ARRAY['grp-002'], NULL, NULL),

-- Jeff Cady: TMT Industry Head (interim, secondary)
('mem-003', 'p002', 'grp-035', 'role-005', 'Industry', 'Industry+Global', FALSE, TRUE, FALSE,
  ARRAY['grp-002','grp-003','grp-004','grp-005'], NULL, ARRAY['grp-035']),

-- Pierpaolo: EMEA Regional Head
('mem-004', 'p003', 'grp-003', 'role-002', 'Geography', 'Regional', TRUE, FALSE, FALSE,
  ARRAY['grp-003'], NULL, NULL),

-- Berthold: DACH Regional Head
('mem-005', 'p004', 'grp-004', 'role-002', 'Geography', 'Regional', TRUE, FALSE, FALSE,
  ARRAY['grp-004'], NULL, NULL),

-- Joe Lai: APAC Regional Head
('mem-006', 'p005', 'grp-005', 'role-002', 'Geography', 'Regional', TRUE, FALSE, FALSE,
  ARRAY['grp-005'], NULL, NULL),

-- Andrew Callaway: Global Healthcare Head
('mem-007', 'p006', 'grp-032', 'role-004', 'Industry', 'Industry+Global', TRUE, FALSE, FALSE,
  ARRAY['grp-002','grp-003','grp-004','grp-005'], NULL, ARRAY['grp-032']),

-- Marie-Soazic Geffroy: Global FIG Head
('mem-008', 'p007', 'grp-030', 'role-004', 'Industry', 'Industry+Global', TRUE, FALSE, FALSE,
  ARRAY['grp-002','grp-003','grp-004','grp-005'], NULL, ARRAY['grp-030']),

-- Basile Benoit: Global Industrials Head
('mem-009', 'p008', 'grp-033', 'role-004', 'Industry', 'Industry+Global', TRUE, FALSE, FALSE,
  ARRAY['grp-002','grp-003','grp-004','grp-005'], NULL, ARRAY['grp-033']),

-- Sanjay Agarwal: India Country Head
('mem-010', 'p009', 'grp-024', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-024'], NULL),

-- Sam Kim: M&A Product Head
('mem-011', 'p010', 'grp-040', 'role-007', 'Product', 'Global', TRUE, FALSE, FALSE,
  NULL, NULL, NULL),

-- Marc Fratepietro: Debt Product Head
('mem-012', 'p011', 'grp-041', 'role-007', 'Product', 'Global', TRUE, FALSE, FALSE,
  NULL, NULL, NULL),

-- Tom Swerling: Equity Product Head
('mem-013', 'p012', 'grp-042', 'role-007', 'Product', 'Global', TRUE, FALSE, FALSE,
  NULL, NULL, NULL),

-- Sreenivasan Iyer: SE Asia Country Head
('mem-014', 'p013', 'grp-020', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-020'], NULL),

-- Emma-Jane Newton: ANZ Country Head
('mem-015', 'p014', 'grp-019', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-019'], NULL),

-- Rui Wang: Greater China Country Head
('mem-016', 'p015', 'grp-023', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-023'], NULL),

-- Emmanuel Hasbanian: France Country Head
('mem-017', 'p016', 'grp-011', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-011'], NULL),

-- Javier Vargas: Latin America Country Head
('mem-018', 'p017', 'grp-018', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-018'], NULL),

-- Kenji Kuromi: Japan Country Head
('mem-019', 'p018', 'grp-021', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-021'], NULL),

-- Jae Huh: Korea Country Head
('mem-020', 'p019', 'grp-022', 'role-003', 'Geography', 'Country', TRUE, FALSE, FALSE,
  NULL, ARRAY['grp-022'], NULL),

-- Freya van Oorsouw: PSFG Industry Head
('mem-021', 'p020', 'grp-036', 'role-004', 'Industry', 'Industry+Global', TRUE, FALSE, FALSE,
  ARRAY['grp-002','grp-003','grp-004','grp-005'], NULL, ARRAY['grp-036']),

-- Future: Healthcare India Head (Industry+Country)
('mem-022', 'p021', 'grp-032', 'role-008', 'Both', 'Industry+Country', TRUE, FALSE, TRUE,
  NULL, ARRAY['grp-024'], ARRAY['grp-032']);
