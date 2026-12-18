# Epic and User Story Traceability

Stories are based on support operations. Evidence and implementation references will be filled in as each milestone is built.

## User stories

| ID | User story | Acceptance evidence |
| --- | --- | --- |
| US-01 | As a Support Agent, I can capture a ticket with customer, product area, impact, and symptoms so the next team can act without chasing missing information. | Guided intake; required-field tests; saved Case |
| US-02 | As a Support Agent, I can see owner, priority, next action, and response/resolution deadlines so I can work the most urgent item first. | Agent LWC and Case page show targets; sample records |
| US-03 | As a Support Lead, I want incidents routed to the product queue matching area and severity so tickets reach an accountable team quickly. | Queue/assignment behavior; create and update tests |
| US-04 | As a Support Lead, I want a warning before a response target is missed and a recorded escalation when it is missed so I can intervene and explain the outcome. | SLA warning/escalation run; audit rows; no duplicate event test |
| US-05 | As a Support Lead, I want to approve a documented exception to a target so a valid customer circumstance is handled transparently. | Approval path, record lock/unlock, approval/rejection actions, audit |
| US-06 | As a Support Operations Admin, I can update target durations by product area and priority without changing Apex so policy revisions are controlled. | Custom Metadata and service test using configuration |
| US-07 | As a Support Agent, I can resolve a ticket only after entering a resolution summary so later work is understandable. | Validation and status transition tests |
| US-08 | As a Support Lead, I can view ageing, open workload, and breach rate by product area so I can shift staffing before customers are affected. | Reports/dashboard with synthetic data and stated business questions |
| US-09 | As a Support Operations Admin, I can load and rerun a ticket seed file without creating duplicate reference records so reporting stays trustworthy. | External ID/upsert evidence; first and second import counts |
| US-10 | As a Support Agent, I can view and update only tickets shared with my team so customer support data is limited to work need. | Two-user Login As proof, sharing config, runAs tests |
| US-11 | As a Support Lead, I can process a large update without missing or duplicating escalations so bulk operations have the same business result as individual work. | 200-record bulk test and Apex assertions |
| US-12 | As a Support Operations Admin, I can identify who changed priority, owner, or SLA override so decisions remain auditable. | Field history and Ticket Escalation Event records |

## Epic A — Data modelling and relational database design (10)

- A.1 Objects and tabs: Account, Contact, Case, Ticket Escalation Event; create only what has a distinct business purpose.
- A.2 Fields and types: required picklists, Date/Time targets, external reference for imports, auto-number for escalation events, help text on override fields.
- A.3 Relationships: standard Account/Contact to Case; Master-Detail from Escalation Event to Case for ownership/audit roll-up; use lookup only for independently managed optional records.
- A.4 Formula and roll-up: formula for elapsed/remaining target state where date arithmetic is valid; master Case roll-up for event count. Test nulls, closed tickets, and breached targets.
- A.5 Data model: Schema Builder screenshot plus authored ERD.

Stories: US-01, US-04, US-06, US-09, US-12.

## Epic B — Solution configuration and data management (6)

- B.1 Dedicated Support Operations Lightning app with focused navigation and utility items.
- B.2 Incident and Service Request record types only if they change required information or process; tailored page layouts.
- B.3 Case Lightning page, Dynamic Forms, and a Path for real support status progression.
- B.4 Product-area queues, assignment rules, escalation settings/automation, and relevant Business Hours.
- B.5 Synthetic seed CSV; External ID/upsert; capture inserted/updated/failed counts and a clean second run.
- B.6 Matching/duplicate rules for customer/ticket references and Storage Usage evidence.

Stories: US-01, US-03, US-06, US-09.

## Epic C — Multi-tier security model (8)

- C.1 Admin, lead, and agent test users with available licences and roles.
- C.2 Least-privilege profiles, permission sets and, where available, permission set group; maintain an access matrix.
- C.3 Field-level security for override reason and internal investigation notes.
- C.4 Private Case OWD and role hierarchy proof using separate agents and a lead.
- C.5 Criteria-based sharing/team access for the correct support group.
- C.6 Track priority, owner, status, and override changes.
- C.7 Prove both insufficient record access and hidden-field behavior as a restricted user.

Stories: US-05, US-10, US-12.

## Epic D — Declarative business logic automation (12)

- D.1 Validation Rules for resolution details, override inputs, and field consistency; document a controlled bypass permission if needed.
- D.2 Before-save Flow for simple classification/defaults; after-save Flow for internal follow-up/escalation event where appropriate; fault paths.
- D.3 Screen Flow for guided ticket intake with conditional details and clear validation.
- D.4 Scheduled path or scheduled Flow for approaching/breached targets, chosen after verifying org capabilities and avoiding duplicate notices.
- D.5 Approval process for SLA exceptions, with entry criteria, lead approval, record locking, approval/rejection actions.
- D.6 200-record create/update bulk proof.

Stories: US-01, US-03, US-04, US-05, US-07, US-11.

## Epic E — Apex programming and platform fundamentals (12)

- E.1 Small policy strategy interface and implementations only where product areas need different target calculation behavior.
- E.2 Custom Metadata for target thresholds and escalation steps; no hard-coded business thresholds.
- E.3 One Case trigger delegating to a handler/service; bulk-safe; justified bypass/custom-metadata switch; user-facing invalid-state errors.
- E.4 Relationship and aggregate SOQL with bind variables; selective queries; no query/DML in loops.
- E.5 Queueable for targeted asynchronous work and Batch Apex for controlled recalculation; add no callout without a real integration requirement.
- E.6 Explain transaction limits and batch size with measurements from implemented tests.
- E.7 UML class diagram matching actual source.

Stories: US-02, US-04, US-06, US-11.

## Epic F — Testing and analytical problem solving (6)

- F.1 Test data factory; positive, negative, 200-record bulk, and System.runAs tests; assertions on behavior.
- F.2 At least 75% per class and 85% overall, plus second-org test evidence where org access permits.
- F.3 Flow debug and Apex debug log evidence.
- F.4 Defect log with symptom, reproduction, root cause/order-of-execution step, fix, regression test, and prevention.

Stories: all stories are verified in tests or UAT.

## Epic G — LWC and MVC (6)

- Agent work panel with loading, empty, and error states.
- Search/filter by status, priority, and SLA state; open ticket; supported action with toast and data refresh.
- Apex controller or UI API data path with sharing/access enforced.
- Record the Model (Case and related policy/event records), View (LWC HTML/CSS), and Controller (JavaScript/Apex) mapping.

Stories: US-02, US-03, US-04.

## Epic H — Custom reporting and analytics (5)

- Reports answer: What is open and ageing? Which product area has most breach risk? What is first-response compliance by priority? How many escalations repeat?
- Summary/matrix report, useful bucket or cross-filter, and dashboard with clear chart choices.
- Folder access and subscriptions limited to intended users.
- Dynamic dashboard proof for two roles if supported by the available licence.

Stories: US-08, US-12.

## Epic I — Documentation, presentation and communication (5)

- Solution design document contains story map, ERD, security matrix, automation inventory, and Flow-versus-Apex decisions.
- GitHub README and commit history; run Apex tests in second org if available.
- Live demo with own voiceover: business problem, app, records, automation/approval, reports, security, debugging/test proof, highlights, conclusion. Confirm whether trainer requires 5–10 or 15–20 minutes.
- Prepare answers for multi-tenancy/governor limits, relationship choice, Flow versus Apex, security layers, and one root-caused defect.

## Delivery gates

1. Vertical slice: Case intake → SLA target → agent work panel → one alert/escalation → evidence.
2. Business completeness: security, approval exception, routing, reporting, imports.
3. Developer evidence: Apex patterns, async recalculation, bulk/runAs tests, LWC error/action states.
4. Submission package: screenshots, ERD/UML, 10 UAT cases, final documentation, demo, GitHub repository.

Do not claim a milestone complete until configuration/source, behavior, and evidence have all been reviewed.
