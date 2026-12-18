# Reviewer Explanation: Head to Tail

Use this as a speaking outline, not as a claim that the org demo has already passed. First deploy and capture the actual outcomes.

## 1. 30-second opening

“My project is **Support Ticket Escalation & SLA Tracking** for fictional SaaS company Cloudnest Software. Support teams need to respond to customer incidents within agreed targets. When cases are spread across queues, leads can miss deadlines and cannot prove when escalation happened. I built a Salesforce solution that assigns configurable response and resolution deadlines, tracks risk, records escalation events without duplicates, and gives agents a work queue.”

## 2. Business scenario

A customer reports that a production integration stopped syncing. An agent opens a Case, sets the product area to Integrations, records the impact, and selects priority. Salesforce calculates the target from policy. As the deadline approaches, the lead can see At Risk; when it passes, batch processing records a durable event. When the agent begins work, Salesforce stamps first response; when the issue is closed, SLA state becomes Met. Reopening starts another SLA cycle and keeps the prior event history.

## 3. Data model

- **Account and Contact:** standard customer organization and requester records.
- **Case:** standard support ticket; Product Area, impact, target timestamps, first response, state, cycle, overdue flag, and escalation count are custom fields.
- **SLA Policy custom metadata:** business configuration keyed by product area and priority. The seed contains six combinations for Core Platform and Integrations at High, Medium, and Low. Values include first-response minutes, resolution minutes, warning window, and optional Business Hours name.
- **Ticket Escalation Event:** custom audit child with an auto-number, type, timestamp, reason, unique event key, and cycle. It is Master-Detail to Case, so event access follows Case access and Case can count its events.
- **SLA Automation Control custom metadata:** a safe configuration switch for Case trigger behavior.

## 4. Automation and code walkthrough

`CaseSlaTrigger` is intentionally thin. It forwards before-insert/before-update records to `CaseSlaTriggerHandler`, which loops through the whole trigger collection. The handler checks the automation switch, validates product area/policy, calculates due times, captures the first response on New → Working, marks closed work Met, and starts a new SLA cycle on reopen.

`SlaPolicyProvider` isolates metadata lookup. `SlaClock` is a strategy interface: `ElapsedTimeSlaClock` adds elapsed minutes; `BusinessHoursSlaClock` calls Salesforce Business Hours APIs if the policy names an active Business Hours record. Seed policies use elapsed time because it makes the first demo deterministic. Business time is an available configuration option, not something to claim is active until configured and tested.

`SlaEscalationBatch` processes open Cases in scopes (default 200), compares each due date with now and the warning window, creates response/resolution risk or breach records, and updates state. `Event_Key__c` uniquely combines Case, SLA cycle, and threshold type. If a scheduled/batch retry happens, the database unique key rejects duplicate copies. `SlaEscalationScheduler` is only a helper; the hourly job should be scheduled once after validation.

`SupportWorkPanel` is the agent-facing Lightning Web Component. It loads visible open Cases, offers New/Working/All filters, displays state and due date, handles loading/empty/error states, and has a refresh action. Its Apex controller uses `with sharing` plus `WITH USER_MODE`.

## 5. Security explanation

Record sharing and field/object permissions are separate layers. `with sharing` respects records shared to the current user. `WITH USER_MODE` enforces object- and field-level access on the query. The permission set is a starting point for Case fields and escalation-event access. A complete reviewer proof still needs agent/lead users, chosen org-wide defaults and roles, and a run-as or login-as test showing both allowed and denied access. Do not claim that proof from the permission-set XML alone.

## 6. Testing explanation

The Apex class currently covers target assignment, first-response stamping, missing product-area rejection, bulk insertion of 200 Cases, and asynchronous escalation creation. `Test.startTest/stopTest` bounds asynchronous execution. The deployment command should run tests and the explicit test command prints coverage. Report observed class and org-wide coverage accurately; 75%/85% thresholds from the rubric are acceptance goals, not guaranteed by source presence.

Manual acceptance still needs ten UAT records with tester, input, expected outcome, actual outcome, and evidence. Additional desired proofs include agent/lead access, reopen/cycle behavior, warning threshold, duplicate batch run, validation, data import, dashboards, and a clean Lightning page demo.

## 7. Platform Developer concepts reviewers may ask

- **Why Case?** It already models customer support and links to Account/Contact, so the solution extends the right standard object instead of creating a duplicate ticket model.
- **Why Custom Metadata?** Policy values are deployable configuration and admins can tune supported targets without editing Apex source.
- **Why Batch Apex?** A periodic scan may involve many records; Batch Apex divides work into bounded scopes and stays within per-transaction limits.
- **Why a handler?** It keeps trigger entry thin and moves business rules to a class that can be tested and maintained.
- **Why a strategy interface?** Elapsed and business-hour clocks are two interchangeable deadline rules; policy selects behavior without duplicate trigger logic.
- **What are governor limits?** Per-transaction caps protect Salesforce's shared multi-tenant runtime. Bulk collection handling and asynchronous scopes help keep queries, DML, CPU, and heap bounded.
- **What does idempotent mean here?** Processing the same case/cycle/threshold twice results in one event, enforced with a unique key.
- **What is the trade-off?** Reprioritizing/reclassifying recalculates target deadlines while retaining the first response and cycle. A production owner should decide and audit whether that should restart targets; current behavior is explicitly documented.
- **What would you add next?** Flow-based guided intake and routing, approved SLA override, resolution-summary validation, role/sharing matrix, report/dashboard, seed import with External ID, richer UAT/coverage, and email notifications only if business owners approve them.

## 8. Close

“The key outcome is that a support deadline becomes visible, configurable, and auditable from ticket intake through escalation. This build demonstrates standard-object extension, custom metadata, Apex trigger patterns, Batch Apex, Business Hours strategy, security-aware LWC access, bulk tests, and Git-based delivery. I have documented what is implemented and what still requires org-side validation.”
