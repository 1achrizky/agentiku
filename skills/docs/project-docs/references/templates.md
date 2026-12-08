# Project Docs Templates

Copy the relevant block and replace `<...>` placeholders. Keep the section order so downstream skills (Tech-docs, WI-builder) can find fields reliably.

## Root README / PRD (`<Project-name>/README.md`)

````markdown
# <Project Name>

> <One-sentence product summary.>

## Overview

<Problem, target users, and why now.>

## Goals and Non-Goals

### Goals

- ...

### Non-Goals

- ...

## Actors and Roles

| Role | Can do | Cannot do |
|---|---|---|
| ... | ... | ... |

## Scope (MVP)

- ...

## Success Metrics

| Metric | Target | How measured |
|---|---|---|
| ... | ... | ... |

## High-Level Flow

1. ...

## Menu Map

| Menu | Directory | Purpose |
|---|---|---|
| <Menu> | <MN1-Menu-Slug> | ... |

## Decisions and Open Questions

| ID | Question | Status | Owner |
|---|---|---|---|
| Q1 | ... | Open | ... |

## Tickets

| Ticket | Category | Scope | Status |
|---|---|---|---|
| ... | New Project | ... | ... |
````

## Menu README (`<MN#-Menu-Slug>/README.md`)

````markdown
# <Menu Name> (<MN#>)

## Purpose

...

## Users and Roles

| Role | Can do |
|---|---|
| ... | ... |

## Features

| Feature | Description | Status |
|---|---|---|
| ... | ... | Planned |

## Sprint Index

| Sprint | Goal | Status | Path |
|---|---|---|---|
| Sprint_1 | ... | Planned | [Sprint_1](Sprints/Sprint_1/README.md) |

## Open Questions

| ID | Question | Status |
|---|---|---|
| Q1 | ... | Open |

## Tickets

| Ticket | Category | Sprint |
|---|---|---|
| ... | ... | ... |
````

## Sprint README (`Sprints/Sprint_<n>/README.md`)

````markdown
# Sprint <n> — <Goal>

## Status

Planned | In Progress | Review | Done

## Source Ticket

- Ticket: <ID or link>
- Category: New Project | Improvement | Bug Fixing

## Goal

...

## Scope

- ...

## Out of Scope

- ...

## Acceptance Criteria

- [ ] ...
- [ ] ...

## Dependencies and Risks

| Item | Impact | Mitigation |
|---|---|---|
| ... | ... | ... |

## Technical Docs

- [UI Flow](Technical/UI_Flow.md)
- [Data Model](Technical/Data_Model.md)
- [API Contract](Technical/API_Contract.md)

## Work Items

- [Backend](Technical/Work_Items/Backend.md)
- [Frontend Web](Technical/Work_Items/Frontend_Web.md)
- [Frontend Mobile](Technical/Work_Items/Frontend_Mobile.md)

## Open Decisions

| ID | Decision needed | Owner | Status |
|---|---|---|---|
| D1 | ... | ... | Open |

## Handoff

- Next: Tech-docs, then WI-builder
- Sprint path: <path>
- Ticket: <ID>
- Open decisions: ...
````

## UI Flow (`Technical/UI_Flow.md`)

````markdown
# UI Flow — <Sprint / Feature>

## Screens

| ID | Screen | Roles | Entry Point | States |
|---|---|---|---|---|
| UI-1 | ... | ... | ... | empty, loading, error, success |

## Flows

### <Flow Name>

1. ...
2. ...

```mermaid
flowchart TD
    A[Start] --> B[Screen]
    B --> C{Decision}
    C -->|Yes| D[Next screen]
    C -->|No| E[Error state]
```

## Edge Cases

- ...

## Open Questions

- ...
````

## Data Model (`Technical/Data_Model.md`)

````markdown
# Data Model — <Sprint / Feature>

## Entities

| Entity | Purpose | Owner |
|---|---|---|
| ... | ... | ... |

## Fields

### <Entity>

| Field | Type | Required | Notes |
|---|---|---|---|
| id | ... | yes | Primary key |
| ... | ... | ... | ... |

## Relationships

| From | Relation | To | Notes |
|---|---|---|---|
| ... | one-to-many | ... | ... |

## Enums and Lifecycles

| Name | Values | Notes |
|---|---|---|
| Status | TODO, PROGRESS, REVIEW, DONE | ... |

## Migration and Compatibility Notes

- ...

## Open Questions

- ...
````

## API Contract (`Technical/API_Contract.md`)

````markdown
# API Contract — <Sprint / Feature>

## 1. Endpoint Overview

| # | Method | Endpoint | Status (CREATE/CHANGE) | Roles |
|---|---|---|---|---|
| 1 | POST | /... | CREATE | Admin Sekolah |
| 2 | PUT | /... | CHANGE | Teacher |

## 2. Endpoint Details

### <METHOD> <Endpoint>

- Notes:
- Authorization: SSO / role / tenant rule
- Headers:

| Header | Required | Notes |
|---|---|---|
| Authorization | yes | Bearer token |
| ... | ... | ... |

- Field Rules:

| Field | Required | Type | Notes |
|---|---|---|---|
| ... | yes | string | ... |

- Request Body:

```json
{
  "example": "value"
}
```

- Responses:
  - `200 OK` or `201 Created`:

```json
{
  "data": {}
}
```

  - `400 Bad Request`:

```json
{
  "error": "validation_failed"
}
```

  - `401 Unauthorized` / `403 Forbidden` / `404 Not Found` / `409 Conflict` as applicable.
````

## Work Items (`Technical/Work_Items/<Lane>.md`)

Use one file per lane: `Backend.md`, `Frontend_Web.md`, `Frontend_Mobile.md`. Prefix IDs with `WI-BE-`, `WI-FEW-`, or `WI-FEM-`.

````markdown
# <Lane> Work Items — <Sprint / Feature>

## 1. Summary

| ID | Title | Related API | Status |
|---|---|---|---|
| WI-BE-1 | ... | POST /... | TODO |
| WI-BE-2 | ... | ... | TODO |

## 2. Detail

### WI-BE-1 — <Title>

- Status: TODO | PROGRESS | REVIEW | DONE
- Related API: <METHOD> <Endpoint>
- Description: ...
- Acceptance Criteria:
  - [ ] ...
  - [ ] ...

### WI-BE-2 — <Title>

- Status: TODO
- Related API: ...
- Description: ...
- Acceptance Criteria:
  - [ ] ...
````

## Handoff Stub

When Tech-docs or WI-builder is unavailable, create the file with this body instead of guessing:

````markdown
# <File Name> — <Sprint / Feature>

> TODO: Produced by <Tech-docs | WI-builder>.

- Source ticket: <ID>
- Sprint path: <path>
- Required sections: <section list from this template>
- Open questions: ...
````
