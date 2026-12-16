# Machine-readable metadata

| File | Kind | Maintained by | Schema |
| --- | --- | --- | --- |
| `knowledge-index.json` | Generated | `scripts/build_indexes.py` | `schemas/knowledge-index.schema.json` |
| `topic-dependencies.json` | Generated | `scripts/build_indexes.py` | `schemas/topic-dependencies.schema.json` |
| `source-registry.json` | Generated from `sources/*.yaml` | `scripts/build_indexes.py` | `schemas/source-registry.schema.json` |
| `dependency-graph.mmd` | Generated (Mermaid) | `scripts/build_indexes.py` | none |
| `skill-matrix.json` | Curated | Phase 4 | `schemas/skill-matrix.schema.json` |
| `technology-radar.json` | Curated | Phase 16 | `schemas/technology-radar.schema.json` |
| `release-compatibility.json` | Curated | Phase 2 and 16 | `schemas/release-compatibility.schema.json` |
| `api-replacement-index.json` | Curated | Phase 12 | `schemas/api-replacement-index.schema.json` |
| `learning-progress-template.json` | Template | copy to `learning-progress.json` (git-ignored) | `schemas/learning-progress.schema.json` |
| `sources/*.yaml` | Curated source fragments, one per domain | authors | `schemas/source.schema.json` |
| `retired-ids.yaml` | Curated | authors | none |

Do not edit generated files by hand; run `python3 scripts/build_indexes.py`.
Curated files must match their Markdown counterparts; the validator checks
their schemas.

Your own learning progress belongs in `metadata/learning-progress.json`,
which `.gitignore` keeps out of the repository.
