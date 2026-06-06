# CA Campaign Finance & Lobbying Schema

A relational schema design for California campaign finance, lobbying activity, and legislative bills — modeled after the public [CalAccess](https://www.sos.ca.gov/campaign-lobbying/cal-access-resources) data domain used in real CalMatters / Digital Democracy reporting.

Final project for DATA 301 (Database Systems) at Cal Poly, advised by Prof. Alex Dekhtyar. Team "Schema Schemers": Colin McDonald, Joseph Dewar, and Zach Riley.

> This is a design artifact — the schema, E-R model, and DDL. The same data domain is the one I later worked with professionally as a Digital Democracy Fellow at CalMatters.

## What's modeled

The schema captures four loosely connected sub-domains:

1. **Entities** — people (lawmakers, candidates, lobbyists) and organizations (lobbying firms, advocacy orgs), unified under a shared `entity` parent for cross-domain relationships.
2. **Committees** — campaign committees with a multi-level subtype hierarchy: controlled vs non-targeted, with non-targeted further split into primarily-formed, ballot-measure, and general-purpose.
3. **Money flow** — expenditures with subtypes for campaign contributions, campaign expenditures, payments, third-party support, and independent expenditures. Each links back to the originating filing.
4. **Legislative activity** — bills, causes, ballot measures, offices, elections, and the bridge tables (`lobby`, `influence`, `control`) that tie money to outcomes.

## Interesting design choices

- **Entity ISA hierarchy.** `person` and `organization` both inherit from `entity` (shared 8-char `entity_id`). Lets bridge tables like `make` and `influence` reference either type without union views.
- **Committee subtyping over three levels** — `campaign_committee` → `non_targeted_committee` → `{primarily_formed, ballot_measure, general_purpose}`. Mirrors how California actually classifies committees in filings.
- **Expenditure subtyping**, same pattern: `expenditure` is the trunk, with five named variants. Lets queries over "all money out" join one table; variant-specific queries pick the leaf.
- **Composite primary keys on filings.** Every monetary record is keyed on `(filing_id, amendment_id)` — California reports use amendments to correct earlier filings, so the schema preserves the amendment trail rather than overwriting it.

## What got pushback

Honest record from the graded logical design:

- The split between `controlled_committee` and the `control` bridge table was called "valid but a poor design choice" — could have been integrated.
- Missed FK from `independent_expenditure` to `campaign`.
- Some constraint specs in the logical design were under-detailed.

The final SQL in this repo addresses some but not all of these.

## Files

```
README.md
sql/
  db-setup.sql       ← CREATE TABLE definitions for all 40+ tables
  db-cleanup.sql     ← DROP TABLE script (idempotent reset)
design/
  table_diagram.drawio   ← editable schema diagram (open in diagrams.net or VS Code drawio extension)
docs/
  logical_design.md      ← full logical schema with per-table attributes, FKs, constraints + grader notes
```

## Run it

```sql
-- Reset (idempotent)
SOURCE sql/db-cleanup.sql;
-- Create schema
SOURCE sql/db-setup.sql;
```

Built against MySQL 8 in MariaDB-compatible mode. No data is included — this is the schema only.

## Credit

Schema and SQL: Colin McDonald, Joseph Dewar, Zach Riley.
Data domain & feedback: Prof. Alex Dekhtyar (Cal Poly Computer Science).
