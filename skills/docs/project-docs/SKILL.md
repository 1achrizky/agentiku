---
name: project-docs
description: "Turn tickets into PRD READMEs and sprint scaffolds."
version: 0.1.0
author: Hermes Agent
license: MIT
platforms: [linux, macos, windows]
metadata:
  hermes:
    tags: [Project-Docs, PRD, README, Sprints, Ticketing, Documentation]
    category: docs
    related_skills: [document-to-action-items, backend-from-spec]
---

# Project Docs

Convert a ticket into a navigable project document tree: a root README/PRD, menu READMEs, and sprint READMEs. This skill owns document structure, sprint lifecycle, and ticket traceability. Technical contracts and work items are downstream deliverables (Tech-docs, WI-builder), not content this skill invents.

## When to Use

- A ticket is categorized New Project, Improvement/New Feature, or Bug Fixing and needs project docs created or updated.
- The user asks to turn a PRD or ticket into `README.md`, create a sprint, or scaffold a project/menu tree.
- Ticketing hands off an issue that needs an overview before technical design starts.
- Don't use for: UI flow, data model, API contract, or work-item detail (hand off to Tech-docs/WI-builder), or for code changes.

## Prerequisites

- The ticket text and ID, plus the target project root. Default to the current repo root; if the docs live elsewhere, confirm the docs root once and use it consistently.
- Existing tree access via `search_files` and `read_file` so names and IDs match what already exists.
- Write project documents in the project's language. Default to the ticket's language (Indonesian ticket means Indonesian docs).

## Procedure

### 1. Classify the ticket

Read the ticket. Extract the goal, requested scope, actors/roles, constraints, and acceptance signals. Classify it as **New Project**, **Improvement (New Feature)**, or **Bug Fixing**. Separate facts from assumptions and list unresolved questions.

Done when category, scope, and open questions are stated in one short brief.

### 2. Map the existing tree

Use `search_files(target='files')` to find existing `README.md`, `Sprints`, and `Sprint_*` directories. Identify the project root, the target menu, and the highest sprint number in that menu. If a root or menu README already exists, read it before writing.

Done when the existing structure and next available sprint number are known.

### 3. Select the write set

| Ticket category | Files to create or update |
|---|---|
| New Project | root `README.md`, at least one `MN#-Menu` README, `Sprints/Sprint_1/README.md`, handoff skeleton |
| Improvement / New Feature | target menu `README.md`, next `Sprints/Sprint_<n>/README.md`, handoff skeleton |
| Bug Fixing | existing sprint `README.md` and affected `Technical/` or `Work_Items/` docs; no new sprint |

Always add the ticket ID under `## Tickets` in every README touched.

Done when the exact files and sprint number are listed.

### 4. Write the root README/PRD

Use `references/templates.md`. Keep it decision-oriented: problem, goals and non-goals, actors, MVP scope, success metrics, menu map, open decisions, tickets. Do not restate sprint detail or invent requirements.

Done when every requirement traces to the ticket or is marked Open.

### 5. Write the menu README

Cover purpose, users and roles, feature list, sprint index, status, and open questions. The sprint index must match the `Sprints/` folders exactly.

Done when the index and folders agree.

### 6. Write the sprint README

Cover sprint goal, source ticket, scope, out of scope, testable acceptance criteria, dependencies, status, and links to the Technical docs. New sprint numbers are contiguous; never renumber existing ones.

Done when each acceptance criterion is checkable and the sprint links resolve.

### 7. Scaffold the downstream handoff

Create the expected paths and stub files only when they do not exist:

- `Technical/UI_Flow.md`
- `Technical/Data_Model.md`
- `Technical/API_Contract.md`
- `Technical/Work_Items/Backend.md`
- `Technical/Work_Items/Frontend_Web.md`
- `Technical/Work_Items/Frontend_Mobile.md`

Each stub carries the source ticket and `TODO` markers. Never fabricate contracts or work items.

Done when the sprint contains the full expected tree and a `## Handoff` block naming the ticket, sprint path, and open decisions.

### 8. Delegate to Tech-docs, then WI-builder

If a `tech-docs` skill or agent is available, delegate with `delegate_task`, passing the sprint path, ticket, scope, and open questions. Tech-docs owns `UI_Flow.md`, `Data_Model.md`, and `API_Contract.md`; WI-builder owns `Work_Items/`. If they are unavailable, stop after the handoff brief and report the missing skill.

Done when the delegation message or handoff note names exact paths and deliverables.

### 9. Verify before reporting

Check tree convention, README links, sprint numbering, ticket traceability, and that nothing beyond the ticket was invented. Report created and updated files plus the handoff target.

Done when every touched file appears in the report with its role.

## Tree and naming

```text
<Project-name>/
├── README.md                      # project overview / PRD
├── <MN1-Menu-Slug>/
│   ├── README.md                  # menu overview
│   └── Sprints/
│       └── Sprint_1/
│           ├── README.md          # sprint overview
│           └── Technical/
│               ├── UI_Flow.md
│               ├── Data_Model.md
│               ├── API_Contract.md
│               └── Work_Items/
│                   ├── Backend.md
│                   ├── Frontend_Web.md
│                   └── Frontend_Mobile.md
└── <MN2-Menu-Slug>/...
```

- Menu: `MN<number>-<Capitalized-Word-Hyphens>`, 1-based and stable (for example `MN1-Academic-Scores`).
- Sprint: `Sprint_<n>`, contiguous within a menu.
- Keep IDs stable; renumber only on explicit request, because other docs link to them.
- If the project already uses a different but consistent convention, follow it and note the deviation instead of silently migrating files.

## Quick Reference

| Need | Action |
|---|---|
| New project | root README + one menu + `Sprint_1` + handoff skeleton |
| New feature | next sprint under the target menu; update menu features |
| Bug fix | update the existing sprint and affected docs; no new sprint |
| Missing technical detail | stub + handoff; never invent |
| Ticket conflicts with existing README | record both and mark Open |

## Pitfalls

- Creating a sprint for a bug fix contradicts the workflow; bug fixes update an existing sprint.
- Copying the whole PRD into menu and sprint READMEs duplicates content and rots fast. Each layer summarizes only its own scope.
- Inventing menu names, sprint goals, API contracts, or acceptance criteria hides missing input; mark them Open instead.
- Renumbering sprints or menus breaks links from tickets and work items.
- A menu sprint index that disagrees with the folders sends readers to missing files.
- Filling Technical stubs with guessed content steals ownership from Tech-docs and WI-builder.
- Writing docs in a different language than the ticket makes review harder; follow the ticket language.

## Verification

- Tree matches the convention, or the project's documented convention.
- Each README has `## Tickets` and a status.
- Menu sprint index equals the actual `Sprints/` directories.
- Sprint acceptance criteria are testable.
- Relative links resolve.
- Handoff brief names ticket, sprint path, and open decisions.
- No requirement exists that cannot be traced to the ticket or an Open item.

## References

- `references/templates.md` — README/PRD, menu, sprint, UI flow, data model, API contract, and work-item templates.
