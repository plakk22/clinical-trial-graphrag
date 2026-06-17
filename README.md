# Clinical Trial GraphRAG

A question-answering system over clinical trial regulatory guidance built with GraphRAG — retrieval that combines vector similarity search with knowledge-graph traversal.

Built as part of The Gen AI Academy — Mastering Agentic AI Bootcamp, Week 2.

---

## What it does

Ask questions about clinical trial estimands, endpoints, statistical methods, sensitivity analyses, and regulatory requirements. The system retrieves relevant document chunks from a vector store and traverses a knowledge graph to connect facts across documents before generating a cited answer.

Example question it handles well:

> "What sensitivity analyses are recommended when an intercurrent event is handled with a hypothetical strategy, and which guidance documents justify them?"

A plain vector search retrieves relevant chunks. The graph layer additionally surfaces how the sensitivity analysis connects to the estimand framework, the intercurrent event strategy, and the specific guidance documents that define each — across sources, not just within one.

---

## Why a graph

In clinical development, the same concepts (estimands, endpoints, statistical methods, intercurrent events) appear across many documents and the relationships between them carry meaning that similarity search alone can't recover. A question that requires connecting a missing-data assumption to a sensitivity analysis to the guidance that recommends it needs graph traversal, not just chunk retrieval.

The system was evaluated with the graph branch on and off. The graph helped on multi-hop questions where the answer was spread across documents, and made no difference on simple definitional questions where one retrieved chunk was enough. That distinction is the point.

---

## Stack

| Component | Technology |
|---|---|
| Workflow builder | n8n (local) |
| Vector store | Supabase (pgvector, 4096-dim) |
| Knowledge graph | Neo4j Aura Free |
| Embeddings | Nebius — Qwen/Qwen3-Embedding-8B |
| Generation | Nebius — meta-llama/Llama-3.3-70B-Instruct |
| Interface | n8n Chat Trigger |

---

## Corpus

11 publicly available regulatory guidance documents (ICH, FDA, EMA — no IP restrictions):

- ICH E6(R3) Good Clinical Practice
- ICH E8(R1) General Considerations for Clinical Studies
- ICH E9 Statistical Principles for Clinical Trials
- ICH E9(R1) Addendum on Estimands and Sensitivity Analysis
- FDA Adaptive Designs for Clinical Trials (2019)
- FDA Cancer Clinical Trial Eligibility Criteria (2020)
- FDA Estimands and Sensitivity Analysis (2021)
- FDA Multiple Endpoints in Clinical Trials (2022)
- FDA Oncology Endpoints (OS, PFS, ORR)
- EMA Reflection Paper on Estimands
- EMA Guideline on Missing Data in Confirmatory Clinical Trials

Ingestion produced:
- 10,920 chunks in Supabase
- 1,114 entities in Neo4j
- 680 relationships in Neo4j

---

## Graph schema

**Entity types (8):**
`RegulatoryGuidance` · `StatisticalMethod` · `Endpoint` · `Estimand` · `InterCurrentEvent` · `SensitivityAnalysis` · `Population` · `TherapeuticArea`

**Relationship types (8):**
`defines` · `references` · `recommends` · `implements` · `justified_by` · `applies_to` · `component_of` · `alternative_to`

---

## Repository contents

```
clinical-trial-graphrag/
├── Clinical_GraphRAG_Ingest_v3.json   # n8n ingest workflow
├── Clinical_GraphRAG_Query.json       # n8n query workflow (chat interface)
├── sql/
│   └── supabase_setup.sql             # pgvector table + match function
├── cypher/
│   └── neo4j_setup.cypher             # constraints + full-text index
└── README.md
```

---

## Setup instructions

### Prerequisites

- n8n running locally
- Supabase project (free tier)
- Neo4j Aura instance (free tier)
- Nebius AI account with API key

### Step 1 — Supabase

Run `sql/supabase_setup.sql` in the Supabase SQL Editor. This creates the `documents` table with a `vector(4096)` column and the `match_documents` RPC function.

### Step 2 — Neo4j

Run `cypher/neo4j_setup.cypher` in the Neo4j query console. This creates uniqueness constraints and the full-text index on entity names.

### Step 3 — n8n credentials

Set up four credentials in n8n before importing either workflow:

| Credential name | Type | Values needed |
|---|---|---|
| Nebius Auth | HTTP Header Auth | Header: `Authorization`, Value: `Bearer YOUR_NEBIUS_KEY` |
| Nebius AI | OpenAI API | API Key: your Nebius key, Base URL: `https://api.studio.nebius.com/v1` |
| Supabase Clinical GraphRAG | Supabase | Project URL + service role key |
| Unnamed credential | HTTP Basic Auth | Neo4j username + password |

### Step 4 — Import workflows

In n8n, create two new workflows and import each JSON file via the ⋮ menu → Import from File.

### Step 5 — Ingest documents

Place your PDF files in the folder referenced by the Read Binary Files node (default: `~/.n8n-files/`). Run the ingest workflow manually. Test with one document first before loading the full corpus.

### Step 6 — Query

Open the query workflow and click Chat. The graph is enabled by default. To run vector-only (no graph), open the Build Context node and change `const useGraph = true` to `const useGraph = false`.

---

## Evaluation results (summary)

5 multi-hop questions run with graph on and off. 5 definitional questions run with graph on only.

| Mode | Multi-hop avg score (1–5) |
|---|---|
| GraphRAG (vector + graph) | 3.50 |
| Vector RAG only | 3.20 |

The graph helped on 3 of 5 multi-hop questions — specifically where the answer required connecting concepts across documents. It made no difference on the other 2, where a single retrieved chunk already contained the answer. Definitional questions averaged 3.40 with the graph on (excluding one retrieval miss).

Full scoring rubric and per-question results in `clinical_graphrag_rubric.md`.

---

## Known limitations

- Entity names are not deduplicated — "Estimand", "estimand", and "estimand(s)" exist as separate nodes, splitting their relationships.
- Citations in generated answers show chunk position ("Doc 3") rather than document name — a labelling issue in the context-building step.
- One definitional question (five estimand attributes) failed due to a retrieval gap, not a generation failure.
- Small corpus means vector search is already strong, limiting the graph's comparative advantage.

---

## Built with AI assistance

This project was built entirely through AI pair-programming (Claude) by a user with no prior coding experience. The SQL, Cypher, JavaScript, and n8n workflow JSON were all generated iteratively from plain-English descriptions. The process included multiple debugging cycles — fixing an embedding dimension mismatch, recovering from a zero-relationships graph caused by MATCH vs MERGE semantics, and rebuilding after an accidental DETACH DELETE destroyed all graph relationships. Those failures and their fixes are documented in the project write-up.
