// Clinical GraphRAG — Neo4j setup
// Run each block separately in the Neo4j query console

// Uniqueness constraints (one per entity type)
CREATE CONSTRAINT IF NOT EXISTS FOR (n:RegulatoryGuidance) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:StatisticalMethod) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Endpoint) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Estimand) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:InterCurrentEvent) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:SensitivityAnalysis) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:Population) REQUIRE n.name IS UNIQUE;
CREATE CONSTRAINT IF NOT EXISTS FOR (n:TherapeuticArea) REQUIRE n.name IS UNIQUE;

// Full-text index used by the query workflow graph search
CREATE FULLTEXT INDEX entityIndex IF NOT EXISTS
FOR (n:ClinicalEntity)
ON EACH [n.name];

// Verify
SHOW INDEXES;
SHOW FULLTEXT INDEXES;
