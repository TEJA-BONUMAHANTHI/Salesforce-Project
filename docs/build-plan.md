# Build Plan and Milestone Tracker

## Current implementation status

The initial Salesforce DX source now includes Case SLA calculation, custom metadata policies, a configurable clock strategy, escalation batch/scheduler, idempotent escalation event records, agent work-queue LWC, permission-set starter, and Apex tests for core, bulk, and asynchronous behavior. Local XML parsing passed for all metadata files. Org deployment, Apex test/coverage review, Lightning page setup, screenshots, and manual UAT evidence remain outstanding; do not report these org checks as complete until recorded.

## Phase 0 — Environment and baseline

- Confirm target Salesforce org, edition/licences, training sandbox status, and available test users.
- Confirm whether GitHub connection is available and choose repository visibility before any remote publication.
- Install/confirm Salesforce CLI and VS Code Salesforce extensions, then authenticate to the named training org.
- Create Salesforce DX project structure, set API version to what the org supports, and capture baseline org details.

## Phase 1 — Vertical slice first

Build one complete, reviewable customer scenario before broad configuration:

1. Agent creates a synthetic Critical Incident Case for a production API outage.
2. The Case is routed to the Product Support queue.
3. SLA policy configuration determines first-response and resolution deadlines.
4. Agent work panel displays urgency and the next action.
5. At the configured warning/breach point, one escalation event is recorded and appears for the Support Lead.
6. A report/dashboard shows the ticket's impact and SLA state.

Capture before/after screenshots and run a positive, negative, and bulk test around the same logic.

## Phase 2 — Complete rubric milestones

### Data and configuration

1. Confirm object model and field dictionary with Schema Builder.
2. Create tabs, app, record types only where required, layouts, Lightning page, and status Path.
3. Set business hours, queues, assignment rules, matching/duplicate rules, and synthetic import/upsert.

### Security

4. Create test users and least-privilege access matrix.
5. Set Case org-wide default, role hierarchy, sharing, permission sets, and field history.
6. Test access as Agent A, Agent B, Lead, and Admin; capture allowed and denied proof.

### Automation and code

7. Add validation and record-triggered flows, guided intake Screen Flow, and controlled approval.
8. Add Custom Metadata SLA policies and Apex service/trigger handler.
9. Add async recalculation, bulk tests, System.runAs tests, and fault/debug evidence.
10. Build LWC panel and verify loading, empty, error, action, toast, and refresh states.

### Analytics and submission

11. Create the report set and dashboard from synthetic ticket data.
12. Execute all UAT cases, 200-record bulk scenario, coverage goals, and second-org run if available.
13. Capture ERD/UML, access matrix, automation inventory, defect analysis, screenshots, and final solution document.
14. Record own-voice demo, verify duration with trainer, complete README and GitHub publishing.

## Commit rhythm

Commit after a coherent, reviewable milestone, not after each edit:

- docs: select project and map real user stories to epics
- feat: build Case intake and SLA policy foundation
- feat: implement routing and escalation automation
- feat: add bulk-safe SLA service and tests
- feat: add secure agent LWC work panel
- docs: add evidence, solution guide and demo script

Never put credentials, exported real customer records, or unsanitized screenshots into Git.

## Required next decision before org implementation

Use the existing Salesforce training org if it is still available. Confirm the org URL/alias and whether the separate testing org mentioned in the rubric exists. Do not put credentials in this repository.
