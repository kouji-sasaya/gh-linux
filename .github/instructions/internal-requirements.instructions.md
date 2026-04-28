---
applyTo: "**/*"
description: "Use when implementing or modifying code/docs/scripts in this repository. Read INTERNAL_REQUIREMENTS.md first and follow its acceptance criteria."
---

# Internal Requirements Enforcement

Before making implementation changes:

1. Read [INTERNAL_REQUIREMENTS.md](../../INTERNAL_REQUIREMENTS.md).
2. Extract relevant requirement IDs.
3. Implement changes to satisfy acceptance criteria.
4. If no relevant requirement exists, ask user whether to add one.

Priority rules:

- Latest user prompt overrides older requirements.
- INTERNAL_REQUIREMENTS overrides README for internal behavior.
