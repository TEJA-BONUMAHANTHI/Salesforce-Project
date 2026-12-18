# Acceptance and UAT Plan

The `CaseSlaTriggerHandlerTest` class automates target calculation, first-response stamping, rejection when no policy exists, 200-record insertion, and asynchronous escalation-event creation. Run it in the target org after deployment. Manual UAT rows below still need a tester, actual result, and evidence capture before they can be marked passed.

Use synthetic records. Record the tester persona, input, expected result, actual result, and evidence file for each run. Do not mark a case passed until the Salesforce behavior is observed.

| Case | Persona | Scenario | Expected result | Story |
| --- | --- | --- | --- | --- |
| UAT-01 | Agent | Submit a complete standard-priority ticket | Case saves, receives an owner, and receives configured response/resolution targets | US-01, US-03 |
| UAT-02 | Agent | Submit without a required customer or impact detail | User sees a clear validation message; invalid record is not saved | US-01 |
| UAT-03 | Agent | Submit a critical production outage | Ticket routes to the critical/product queue and shows the shortest configured target | US-02, US-03, US-06 |
| UAT-04 | Agent | Resolve a ticket without resolution summary | Save is blocked with an actionable message | US-07 |
| UAT-05 | Agent | Resolve with summary and resolution timestamp | Ticket closes and history records the status transition | US-07, US-12 |
| UAT-06 | System/Lead | Ticket approaches response deadline | One internal warning/escalation is created and appears in lead work view | US-04 |
| UAT-07 | System/Lead | Reprocess an already escalated ticket | No duplicate event/notification is created | US-04, US-11 |
| UAT-08 | Agent/Lead | Request and approve an SLA exception with reason | Request is locked during approval, decision is audited, approved target is updated | US-05 |
| UAT-09 | Agent A/Agent B | Agent A opens a ticket owned by another private team | Agent A cannot access it; lead with hierarchy/team access can access it | US-10 |
| UAT-10 | Admin | Import same synthetic external ticket IDs twice | First run inserts expected rows; second run updates existing rows and creates no duplicates | US-09 |

## Apex test matrix

- Positive: target calculation for every supported category/priority pair.
- Boundary: target due exactly now, before now, null response timestamp, completed ticket, reopened ticket.
- Negative: unsupported policy, invalid transition, missing override reason.
- Bulk: 200 Cases created/updated in one transaction; assert target values, routing and no duplicate events.
- Security: System.runAs agent and lead to verify sharing-aware behavior.
- Async: enqueue/schedule worker, use Test.startTest/Test.stopTest, assert persisted outcome.

## Defect log template

| ID | Symptom/repro | Root cause and order-of-execution point | Fix | Regression test | Evidence |
| --- | --- | --- | --- | --- | --- |
| BUG-01 | Fill after observing a real defect | Fill after analysis | Fill after fix | Add test id | Screenshot/log |

## Evidence naming

Use stable names such as A-1-objects.png, C-7-agent-denied.png, D-6-bulk-200.png, E-3-trigger-test.png, F-2-coverage.png, and H-3-dashboard.png. Include sanitized screenshots only.
