-- ============================================================================
-- Course: Databases and Data Visualization in Biotechnology (BSc)
-- Topic: 3. Interrogating Data with SQL
-- Database: simple_biotech
-- Dialect: ANSI SQL / SQLite 3 / PostgreSQL compatible
-- ============================================================================



-- Clean up existing tables if re-running
PRAGMA foreign_keys = OFF;
DROP TABLE IF EXISTS measurements;
DROP TABLE IF EXISTS samples;
DROP TABLE IF EXISTS genes;
PRAGMA foreign_keys = ON;

-- ----------------------------------------------------------------------------
-- 1. Table: genes (Genomic Reference Catalog)
-- ----------------------------------------------------------------------------
CREATE TABLE genes (
    gene_id INTEGER PRIMARY KEY,
    gene_symbol TEXT NOT NULL UNIQUE,
    chromosome TEXT NOT NULL,
    pathway TEXT NOT NULL,
    notes TEXT
);

-- ----------------------------------------------------------------------------
-- 2. Table: samples (Biological Specimens & Cohorts)
-- ----------------------------------------------------------------------------
CREATE TABLE samples (
    sample_id TEXT PRIMARY KEY,
    sample_name TEXT NOT NULL,
    group_name TEXT NOT NULL CHECK (group_name IN ('Control', 'Treated')),
    tissue TEXT NOT NULL,
    batch INTEGER NOT NULL
);

-- ----------------------------------------------------------------------------
-- 3. Table: measurements (Quantitative Assay Readouts)
-- ----------------------------------------------------------------------------
CREATE TABLE measurements (
    measurement_id INTEGER PRIMARY KEY,
    sample_id TEXT NOT NULL REFERENCES samples(sample_id),
    gene_id INTEGER NOT NULL REFERENCES genes(gene_id),
    expression_value REAL NOT NULL CHECK (expression_value >= 0),
    quality_score INTEGER NOT NULL CHECK (quality_score BETWEEN 0 AND 100)
);

-- Indexes for fast joins and foreign key checks
CREATE INDEX idx_measurements_sample ON measurements(sample_id);
CREATE INDEX idx_measurements_gene ON measurements(gene_id);

-- ============================================================================
-- INSERT SEED DATA
-- ============================================================================

-- 1. Insert Genes (5 records; Gene 5 'TNF' has NULL notes & 0 measurements)
INSERT INTO genes (gene_id, gene_symbol, chromosome, pathway, notes) VALUES
(1, 'TP53',  '17', 'DNA Repair', 'Tumor suppressor p53'),
(2, 'EGFR',  '7',  'Signaling',  'Growth factor receptor'),
(3, 'BRCA1', '17', 'DNA Repair', 'DNA repair associated'),
(4, 'KRAS',  '12', 'Signaling',  'GTPase signal transducer'),
(5, 'TNF',   '6',  'Immunity',   NULL);

-- 2. Insert Samples (5 records; Sample 'S05' has 0 measurements)
INSERT INTO samples (sample_id, sample_name, group_name, tissue, batch) VALUES
('S01', 'Sample_A', 'Control', 'Liver',  1),
('S02', 'Sample_B', 'Control', 'Breast', 1),
('S03', 'Sample_C', 'Treated', 'Liver',  2),
('S04', 'Sample_D', 'Treated', 'Breast', 2),
('S05', 'Sample_E', 'Treated', 'Brain',  2);

-- 3. Insert Measurements (8 records)
INSERT INTO measurements (measurement_id, sample_id, gene_id, expression_value, quality_score) VALUES
(101, 'S01', 1, 4.2, 98),
(102, 'S01', 2, 7.1, 94),
(103, 'S02', 1, 4.5, 99),
(104, 'S02', 2, 6.8, 91),
(105, 'S03', 1, 8.4, 97),
(106, 'S03', 2, 11.2, 95),
(107, 'S04', 3, 2.1, 88),
(108, 'S04', 4, 9.5, 96);
