# Developer Walkthrough and Interview Notes

## Business flow

1. An agent creates a standard Salesforce Case and chooses Product Area and Priority.
2. `CaseSlaTrigger` delegates to `CaseSlaTriggerHandler`. It reads the matching `SLA_Policy__mdt` record and sets first-response and resolution deadlines.
3. The clock strategy chooses elapsed minutes when the policy has no Business Hours name. If a name is configured, `BusinessHoursSlaClock` resolves that active `BusinessHours` record and uses Salesforce's business-time calculation.
4. When the Case leaves New, the handler stamps first response. Closing before the resolution deadline sets the SLA state to Met; closing after it remains Breached. Reopening clears the response timestamp, recalculates targets, and starts a new SLA cycle while leaving old escalation events attached to the Case.
5. `SlaEscalationBatch` checks open Cases in scopes of up to 200. It creates an at-risk or breach event keyed by Case, SLA cycle, and threshold type. The unique key makes reruns idempotent.
6. `SupportWorkPanel` calls a sharing-aware Apex controller. `WITH USER_MODE` enforces the running user's object and field permissions in addition to record sharing.

## Why Apex for this slice?

Target calculation must run synchronously on every Case insert/update and be bulk safe, while the periodic deadline scan needs Batch Apex for bounded processing. These are good places to show a handler, a small strategy interface, and asynchronous processing. Flow could later own assignment/routing, guided intake, or manager approval; keep simple business orchestration declarative when the real requirements are established.

## Important implementation choices

- **Standard Case:** uses the support lifecycle and Account/Contact relationships already provided by Salesforce.
- **Custom Metadata:** lets an admin change policy values without redeploying Apex. Developer-controlled metadata is versioned with source.
- **Master-detail event:** escalation events inherit Case sharing and support an escalation-count roll-up. Events cannot exist independently of their Case.
- **Elapsed time by default:** deterministic for the training org and tests. Business-hour behavior is available through the clock strategy once named Business Hours are configured.
- **Unique Event Key:** prevents a repeated hourly scan from generating another copy of the same threshold event in the same SLA cycle.
- **No outbound email:** escalation is auditable in Salesforce; no real user is messaged by this training build.

## Apex ideas to explain

- **Bulk safety:** trigger logic loops over `Trigger.new`; there is no SOQL or DML in the per-Case loop. Batch scope is 200, and event/Case writes are collection DML.
- **Governor limits:** Salesforce shares compute resources across tenants, so Apex must keep SOQL, DML, CPU, and heap usage bounded. Moving the time scan to Batch Apex makes processing restartable in bounded scopes.
- **Security:** `with sharing` applies record-level sharing; `WITH USER_MODE` also checks CRUD/FLS for the LWC query. These layers solve different access questions.
- **Test isolation:** tests use synthetic Cases and Salesforce's deployed metadata configuration. `Test.startTest/stopTest` runs asynchronous work in the test boundary.
- **Idempotency:** an event is identified by a stable business key rather than whether a batch happened to run once. The unique field provides database enforcement under retries/races.
- **Trade-off:** the current implementation recalculates targets when product area or priority changes, but it keeps the same SLA cycle and first-response timestamp. Reopening starts a new cycle. A production design should agree with support leadership on reprioritization rules and audit them explicitly.

## Demo facts to state accurately

Org deployment, automated test results/coverage, page activation, role switching, 10 UAT runs, and screenshots must be recorded after running them in the target org. Source presence alone is not proof that those runtime steps passed. The current automated test class covers policy deadlines, first response, missing product-area validation, a 200-Case insert, and escalation processing; it does not yet prove every rubric scenario.
