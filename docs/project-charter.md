# Project Charter

## 1. Business problem

Cloudnest Software's support team receives product incidents and service requests from customers. Urgent issues can sit in a general queue, agents may not know the response deadline, and managers cannot quickly see which tickets are approaching or have missed a target. The solution gives agents a guided intake and work queue, makes the next action and SLA visible, routes work to the appropriate support group, and gives team leads a trustworthy view of ageing and breach risk.

This is a fictional training scenario. The project will use synthetic customer and ticket data only.

## 2. Outcomes

- Every in-scope ticket has a customer, category, priority, owner, and auditable status.
- Response and resolution targets are calculated from configurable policy.
- Agents can see what is due next; team leads can identify tickets needing action.
- Routing and escalation are repeatable and traceable.
- Restricted users cannot read fields or records outside their job needs.
- Managers can answer operational questions from reports and a dashboard.

## 3. Personas

| Persona | Responsibilities | Access intent |
| --- | --- | --- |
| Support Agent | Create and update assigned tickets, log customer contact, resolve work | Work assigned queue/team tickets; no setup or policy administration |
| Support Lead | Monitor queues and SLA risk, reassign or escalate, review team performance | Read team tickets and perform documented lead actions |
| Support Operations Admin | Maintain routing/SLA configuration, users, and reporting | Configure the application and view operational data |

Check the actual licences available in the target org before finalizing test users and screenshots. The rubric asks for the licence page and role-switching proof.

## 4. Scope

### In scope

- Standard Case as the support ticket record, with Incident and Service Request record types only where they improve the business process.
- A small data model for customers/contacts, SLA policy configuration, and ticket escalation history.
- Ticket capture, validation, duplicate prevention, queue routing, agent handoff, and status progression.
- Business-hours-aware response and resolution targets; warning and escalation when a deadline is at risk or missed.
- Guided intake screen for support staff and an agent-facing Lightning Web Component work panel.
- Least-privilege access, private record visibility, field security, and history tracking.
- Reports and a dashboard for ageing, open workload, priority, and SLA performance.
- Apex and Flow tests, a 200-record bulk exercise, 10 end-to-end UAT cases, documentation, screenshots, and a live demo.

### Out of scope

- Real customer PII, payment data, or production integrations.
- A public Experience Cloud portal, omnichannel telephony, live email-to-case setup, or paid add-ons.
- A production-grade external SLA engine. This is a portfolio implementation in a training org.
- Automated customer communications to real recipients.

## 5. Proposed data model

| Entity | Purpose | Relationship |
| --- | --- | --- |
| Account | Customer organisation | Standard Salesforce object |
| Contact | Customer contact | Standard Contact-to-Account relationship |
| Case | Support ticket and primary workflow record | Links to Account and Contact; standard Case fields are reused |
| SLA Policy | Business policy for category/priority targets | Custom Metadata Type keyed by category and priority; avoids policy values hard-coded in code |
| Ticket Escalation Event | Audit detail for each escalation or override | Master-Detail to Case so ticket owns its event history and can roll up escalation count |

Verify precise field names and relationship behavior in the target org before implementation. Candidate Case fields include Product Area, Severity, First Response Due At, Resolution Due At, First Response At, SLA State, and Escalation Count. SLA timestamps use Date/Time fields and must be calculated consistently with configured business hours.

## 6. Key business rules

1. A ticket must have a customer, clear subject/description, product area, and valid priority.
2. A resolved ticket must have a resolution summary and a resolution timestamp.
3. First-response and resolution targets come from active SLA configuration for the ticket's category and priority.
4. Reopening a ticket starts a new work cycle without erasing prior response/escalation audit history.
5. A ticket is warned or escalated only once per threshold crossing; repeated updates must not create duplicate events.
6. A policy exception requires a reason and Support Lead approval; every decision is recorded.
7. Bulk operations must stay within governor limits and preserve the same outcome as a single-record change.

## 7. Flow-versus-Apex decisions

| Need | Planned choice | Reason |
| --- | --- | --- |
| Required fields and simple consistency checks | Validation Rules | Declarative, immediate explanation to the user |
| Set simple fields on Case save | Before-save Record-Triggered Flow | Same-record changes without an extra update |
| Create escalation audit row and notify internal owner | After-save Flow where one record event is sufficient | Related-record orchestration is easy to inspect |
| Guided ticket intake | Screen Flow | Steps and conditional questions are user-facing |
| SLA calculation shared by UI, triggers, and batch | Apex service behind a small interface | Reusable logic, deterministic tests, and clear bulk behavior |
| Recalculate existing open tickets after policy changes | Batch Apex launched/scheduled under controlled conditions | Processes records in chunks instead of one transaction |
| Display/filter the agent queue and refresh after an action | LWC with Apex controller or UI API | Focused agent experience with explicit loading/error states |

Record final implementation choices and reasons if org capabilities or licences require a change.

## 8. Non-functional requirements

- No secrets or real personal data in source control.
- Enforce sharing and field access in UI and Apex; a hidden page-layout field is not security.
- Apex queries and DML are outside loops; errors are actionable and do not silently disappear.
- Key logic has positive, negative, and bulk tests; tests do not depend on pre-existing org data.
- Every visible claim in the demo is backed by a working record, configuration page, report, test result, or security proof.

## 9. Risks and assumptions

- The announcement gives a December 6 deadline. Current date is December 18, so that stated deadline has passed; optimize for earliest feasible submission and confirm late submission with the trainer.
- The rubric is broad: nine Epics, coverage targets, second-org Apex test run, screenshots, and a demo whose duration differs between the rubric sections. Confirm whether the trainer wants 5–10 or 15–20 minutes.
- Target-org licence and feature availability are unknown. Verify before choosing sharing proof, Flow features, or a second-org deployment approach.
- Salesforce CLI was not found on PATH at kickoff.
