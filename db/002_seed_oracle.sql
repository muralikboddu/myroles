-- ============================================================
-- IBCM Role & Teams Service — Oracle Seed Data
-- Run after 001_schema_oracle.sql
-- ============================================================
-- Oracle differences from PostgreSQL seed:
--   Multi-row VALUES not supported → individual INSERT statements
--   TRUE/FALSE                     → 1/0
--   ARRAY[...]                     → rows in MEMBERSHIP_COVERAGE
--   NULL email handled natively
-- ============================================================

-- -----------------------------------------------
-- LABELS
-- -----------------------------------------------
INSERT INTO labels (id, name, track, description)
  VALUES ('lbl-geo',  'Geography', 'Geography', 'Geographic coverage label');
INSERT INTO labels (id, name, track, description)
  VALUES ('lbl-ind',  'Industry',  'Industry',  'Industry coverage group label');
INSERT INTO labels (id, name, track, description)
  VALUES ('lbl-prod', 'Product',   'Product',   'Capital markets product label');
INSERT INTO labels (id, name, track, description)
  VALUES ('lbl-both', 'Both',      'Both',      'Dual track label');

-- -----------------------------------------------
-- ROLES
-- -----------------------------------------------
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-001','Global Head','Global','Both',0,'Global','Global head of IBCM');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-002','Regional Head','Regional','Geography',0,'Regional','Head of a geographic region');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-003','Country Head','Country','Geography',0,'Country','Head of a country coverage group');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-004','Industry Head','Global','Industry',0,'Industry+Global','Global head of an industry coverage group');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-005','Industry Head (Interim)','Global','Industry',1,'Industry+Global','Interim global head of an industry coverage group');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-006','Co-Head Industry','Global','Industry',0,'Industry+Global','Co-head of an industry coverage group');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-007','Product Head','Global','Product',0,'Global','Global head of a capital markets product');
INSERT INTO roles (id, name, scope, track, is_interim, scope_type, description)
  VALUES ('role-008','Industry+Country Head','Country','Both',0,'Industry+Country','Head of an industry within a specific country');

-- -----------------------------------------------
-- GROUPS — Root
-- -----------------------------------------------
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-001','GLOBAL','Root','Both','lbl-both',NULL);

-- Regions
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-002','Americas','Region','Geography','lbl-geo','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-003','EMEA excl. DACH','Region','Geography','lbl-geo','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-004','DACH','Region','Geography','lbl-geo','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-005','Asia Pacific','Region','Geography','lbl-geo','grp-001');

-- Countries: EMEA
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-011','France','Country','Geography','lbl-geo','grp-003');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-012','Italy','Country','Geography','lbl-geo','grp-003');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-013','Iberia','Country','Geography','lbl-geo','grp-003');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-014','Benelux','Country','Geography','lbl-geo','grp-003');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-015','Nordics','Country','Geography','lbl-geo','grp-003');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-016','Israel','Country','Geography','lbl-geo','grp-003');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-017','CEEMEA','Country','Geography','lbl-geo','grp-003');

-- Countries: Americas
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-018','Latin America','Country','Geography','lbl-geo','grp-002');

-- Countries: Asia Pacific
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-019','ANZ','Country','Geography','lbl-geo','grp-005');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-020','SE Asia','Country','Geography','lbl-geo','grp-005');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-021','Japan','Country','Geography','lbl-geo','grp-005');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-022','Korea','Country','Geography','lbl-geo','grp-005');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-023','Greater China','Country','Geography','lbl-geo','grp-005');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-024','India','Country','Geography','lbl-geo','grp-005');

-- Industries
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-030','FIG','Industry','Industry','lbl-ind','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-031','Consumer','Industry','Industry','lbl-ind','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-032','Healthcare','Industry','Industry','lbl-ind','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-033','Industrials, Infra & Utilities','Industry','Industry','lbl-ind','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-034','REGLL','Industry','Industry','lbl-ind','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-035','TMT','Industry','Industry','lbl-ind','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-036','PSFG','Industry','Industry','lbl-ind','grp-001');

-- Products
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-040','M&A','Product','Product','lbl-prod','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-041','Capital Markets - Debt','Product','Product','lbl-prod','grp-001');
INSERT INTO groups (id, name, type, track, label_id, parent_group_id)
  VALUES ('grp-042','Capital Markets - Equity','Product','Product','lbl-prod','grp-001');

-- -----------------------------------------------
-- PERSONS
-- -----------------------------------------------
INSERT INTO persons (id, name, email, initials)
  VALUES ('p001','Alison Harding-Jones','alison.harding-jones@db.com','AH');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p002','Jeff Cady','jeff.cady@db.com','JC');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p003','Pierpaolo Di Stefano','pierpaolo.distefano@db.com','PD');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p004','Berthold Fuerst','berthold.fuerst@db.com','BF');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p005','Joe Lai','joe.lai@db.com','JL');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p006','Andrew Callaway','andrew.callaway@db.com','AC');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p007','Marie-Soazic Geffroy','marie.geffroy@db.com','MG');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p008','Basile Benoit','basile.benoit@db.com','BB');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p009','Sanjay Agarwal','sanjay.agarwal@db.com','SA');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p010','Sam Kim','sam.kim@db.com','SK');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p011','Marc Fratepietro','marc.fratepietro@db.com','MF');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p012','Tom Swerling','tom.swerling@db.com','TS');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p013','Sreenivasan Iyer','sreenivasan.iyer@db.com','SI');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p014','Emma-Jane Newton','emma.newton@db.com','EN');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p015','Rui Wang','rui.wang@db.com','RW');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p016','Emmanuel Hasbanian','emmanuel.hasbanian@db.com','EH');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p017','Javier Vargas','javier.vargas@db.com','JV');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p018','Kenji Kuromi','kenji.kuromi@db.com','KK');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p019','Jae Huh','jae.huh@db.com','JH');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p020','Freya van Oorsouw','freya.vanoorsouw@db.com','FO');
INSERT INTO persons (id, name, email, initials)
  VALUES ('p021','Future HC India Head',NULL,'FH');

-- -----------------------------------------------
-- MEMBERSHIPS
-- -----------------------------------------------

-- mem-001: Alison — Global Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-001','p001','grp-001','role-001','Both','Global',1,0,0);

-- mem-002: Jeff Cady — Americas Regional Head (primary)
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-002','p002','grp-002','role-002','Geography','Regional',1,0,0);

-- mem-003: Jeff Cady — TMT Industry Head (interim, secondary)
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-003','p002','grp-035','role-005','Industry','Industry+Global',0,1,0);

-- mem-004: Pierpaolo — EMEA Regional Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-004','p003','grp-003','role-002','Geography','Regional',1,0,0);

-- mem-005: Berthold — DACH Regional Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-005','p004','grp-004','role-002','Geography','Regional',1,0,0);

-- mem-006: Joe Lai — APAC Regional Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-006','p005','grp-005','role-002','Geography','Regional',1,0,0);

-- mem-007: Andrew Callaway — Global Healthcare Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-007','p006','grp-032','role-004','Industry','Industry+Global',1,0,0);

-- mem-008: Marie-Soazic — Global FIG Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-008','p007','grp-030','role-004','Industry','Industry+Global',1,0,0);

-- mem-009: Basile Benoit — Global Industrials Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-009','p008','grp-033','role-004','Industry','Industry+Global',1,0,0);

-- mem-010: Sanjay Agarwal — India Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-010','p009','grp-024','role-003','Geography','Country',1,0,0);

-- mem-011: Sam Kim — M&A Product Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-011','p010','grp-040','role-007','Product','Global',1,0,0);

-- mem-012: Marc Fratepietro — Debt Product Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-012','p011','grp-041','role-007','Product','Global',1,0,0);

-- mem-013: Tom Swerling — Equity Product Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-013','p012','grp-042','role-007','Product','Global',1,0,0);

-- mem-014: Sreenivasan Iyer — SE Asia Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-014','p013','grp-020','role-003','Geography','Country',1,0,0);

-- mem-015: Emma-Jane Newton — ANZ Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-015','p014','grp-019','role-003','Geography','Country',1,0,0);

-- mem-016: Rui Wang — Greater China Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-016','p015','grp-023','role-003','Geography','Country',1,0,0);

-- mem-017: Emmanuel Hasbanian — France Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-017','p016','grp-011','role-003','Geography','Country',1,0,0);

-- mem-018: Javier Vargas — Latin America Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-018','p017','grp-018','role-003','Geography','Country',1,0,0);

-- mem-019: Kenji Kuromi — Japan Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-019','p018','grp-021','role-003','Geography','Country',1,0,0);

-- mem-020: Jae Huh — Korea Country Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-020','p019','grp-022','role-003','Geography','Country',1,0,0);

-- mem-021: Freya van Oorsouw — PSFG Industry Head
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-021','p020','grp-036','role-004','Industry','Industry+Global',1,0,0);

-- mem-022: Future Healthcare India Head (Industry+Country)
INSERT INTO memberships (id, person_id, group_id, role_id, track, scope_type, is_primary, is_interim, is_future)
  VALUES ('mem-022','p021','grp-032','role-008','Both','Industry+Country',1,0,1);

-- -----------------------------------------------
-- MEMBERSHIP_COVERAGE
-- Replaces PostgreSQL arrays
-- Pattern: mc-{membership_num}-{R|C|I}-{seq}
-- -----------------------------------------------

-- mem-002: Jeff Cady Americas — coverage_regions: [grp-002]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-002-R-1','mem-002','REGION','grp-002');

-- mem-003: Jeff Cady TMT — coverage_regions: all 4 regions
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-003-R-1','mem-003','REGION','grp-002');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-003-R-2','mem-003','REGION','grp-003');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-003-R-3','mem-003','REGION','grp-004');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-003-R-4','mem-003','REGION','grp-005');
-- coverage_industries: [grp-035 TMT]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-003-I-1','mem-003','INDUSTRY','grp-035');

-- mem-004: Pierpaolo EMEA — coverage_regions: [grp-003]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-004-R-1','mem-004','REGION','grp-003');

-- mem-005: Berthold DACH — coverage_regions: [grp-004]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-005-R-1','mem-005','REGION','grp-004');

-- mem-006: Joe Lai APAC — coverage_regions: [grp-005]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-006-R-1','mem-006','REGION','grp-005');

-- mem-007: Andrew Callaway Healthcare — coverage_regions: all 4, coverage_industries: [grp-032]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-007-R-1','mem-007','REGION','grp-002');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-007-R-2','mem-007','REGION','grp-003');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-007-R-3','mem-007','REGION','grp-004');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-007-R-4','mem-007','REGION','grp-005');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-007-I-1','mem-007','INDUSTRY','grp-032');

-- mem-008: Marie-Soazic FIG — coverage_regions: all 4, coverage_industries: [grp-030]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-008-R-1','mem-008','REGION','grp-002');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-008-R-2','mem-008','REGION','grp-003');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-008-R-3','mem-008','REGION','grp-004');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-008-R-4','mem-008','REGION','grp-005');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-008-I-1','mem-008','INDUSTRY','grp-030');

-- mem-009: Basile Industrials — coverage_regions: all 4, coverage_industries: [grp-033]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-009-R-1','mem-009','REGION','grp-002');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-009-R-2','mem-009','REGION','grp-003');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-009-R-3','mem-009','REGION','grp-004');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-009-R-4','mem-009','REGION','grp-005');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-009-I-1','mem-009','INDUSTRY','grp-033');

-- mem-010: Sanjay India — coverage_countries: [grp-024]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-010-C-1','mem-010','COUNTRY','grp-024');

-- mem-014: Sreenivasan SE Asia — coverage_countries: [grp-020]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-014-C-1','mem-014','COUNTRY','grp-020');

-- mem-015: Emma-Jane ANZ — coverage_countries: [grp-019]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-015-C-1','mem-015','COUNTRY','grp-019');

-- mem-016: Rui Wang Greater China — coverage_countries: [grp-023]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-016-C-1','mem-016','COUNTRY','grp-023');

-- mem-017: Emmanuel France — coverage_countries: [grp-011]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-017-C-1','mem-017','COUNTRY','grp-011');

-- mem-018: Javier Latin America — coverage_countries: [grp-018]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-018-C-1','mem-018','COUNTRY','grp-018');

-- mem-019: Kenji Japan — coverage_countries: [grp-021]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-019-C-1','mem-019','COUNTRY','grp-021');

-- mem-020: Jae Huh Korea — coverage_countries: [grp-022]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-020-C-1','mem-020','COUNTRY','grp-022');

-- mem-021: Freya PSFG — coverage_regions: all 4, coverage_industries: [grp-036]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-021-R-1','mem-021','REGION','grp-002');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-021-R-2','mem-021','REGION','grp-003');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-021-R-3','mem-021','REGION','grp-004');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-021-R-4','mem-021','REGION','grp-005');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-021-I-1','mem-021','INDUSTRY','grp-036');

-- mem-022: Future Healthcare India — coverage_countries: [grp-024], coverage_industries: [grp-032]
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-022-C-1','mem-022','COUNTRY','grp-024');
INSERT INTO membership_coverage (id, membership_id, coverage_type, covered_grp_id)
  VALUES ('mc-022-I-1','mem-022','INDUSTRY','grp-032');

COMMIT;

-- -----------------------------------------------
-- Verification queries
-- -----------------------------------------------
-- SELECT COUNT(*) FROM persons;           -- 21
-- SELECT COUNT(*) FROM groups;            -- 30
-- SELECT COUNT(*) FROM memberships;       -- 22
-- SELECT COUNT(*) FROM membership_coverage; -- 37

-- Test roll-up for Jeff Cady Americas:
-- SELECT * FROM TABLE(pkg_ibcm.fn_rollup_chain('p002','grp-002'));

-- Test who covers India:
-- SELECT vmd.person_name, vmd.role_name, vmd.group_name
-- FROM   membership_coverage mc
-- JOIN   v_membership_detail vmd ON vmd.membership_id = mc.membership_id
-- WHERE  mc.coverage_type = 'COUNTRY'
-- AND    mc.covered_grp_id = 'grp-024';
