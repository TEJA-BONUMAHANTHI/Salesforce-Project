# Support Ticket Escalation & SLA Tracking

**Selected title:** Support Ticket Escalation & SLA Tracking  
**Fictional client:** Cloudnest Software  
**Domain:** SaaS & High-Tech

Support tickets can wait too long, breach response targets, or get lost between teams. Cloudnest needs one reliable workflow to capture, prioritize, route, escalate, and report customer issues.

This Salesforce CRM project is based on the supplied 200-title list and project documentation rubric. Features map to real support scenarios and user stories.

## Project status

- [x] Selected an exact title from the provided project-title list.
- [x] Reviewed the supplied documentation rubric.
- [x] Defined the business problem, first-pass scope, and Epic traceability.
- [x] Confirm the Salesforce Developer Edition org.
- [x] Deploy the Salesforce DX implementation slice to the org.
- [x] Run the project Apex test suite (9/9 tests passed; all project Apex components met the deployment coverage threshold).
- [x] Activate and verify the Home page in the Sales app.
- [ ] Add realistic demo Cases and capture Salesforce evidence.
- [ ] Complete screenshots, solution document, and demo recording.
- [x] Publish project planning commits to the supplied GitHub repository.

## Repository map

- docs/project-charter.md — business context, personas, scope, design decisions.
- docs/epic-traceability.md — realistic user stories mapped to the required Epics.
- force-app/ — Salesforce metadata, Apex, trigger, permission set, and LWC source.
- evidence/ — milestone and test screenshots, organized by Epic.

## Build principles

1. Start from a real support outcome: respond and resolve within a customer-facing target.
2. Reuse standard Case where it fits; add custom data only for a real business concept.
3. Put changeable SLA thresholds in configuration, not hard-coded Apex.
4. Prefer Flow for straightforward orchestration; use bulk-safe Apex where code is justified.
5. Prove access with separate users and System.runAs tests, not just Setup screenshots.
6. Keep a working commit at each completed milestone and record evidence alongside it.

## Implementation notes

Standard Salesforce Case records are the tickets. Custom Metadata holds SLA targets by product area and priority. A Case trigger calculates deadlines and captures first response, a batch/scheduler records approaching or breached targets idempotently, and the agent work-queue LWC presents open cases. Policies default to elapsed minutes for a predictable demo; configuring a Business Hours name switches deadline calculation to Salesforce Business Hours. No outbound customer messages are sent. The implementation was deployed to the target Developer Edition org on 2026-12-19. `CaseSlaTriggerHandlerTest` passed 9/9 tests, and every project Apex component met Salesforce's per-component coverage requirement for the specified-test deployment. This is not a claim that the whole org has 75% average coverage: the org contains unrelated Apex classes outside this project. The `Cloudnest Support SLA Home` Lightning page contains one **Support SLA Work Queue** component and is active as the Sales app default; the org-wide Home default was left unchanged. The preview loads successfully, with the empty state shown until demo Cases are added. Reviewer screenshots and the demo recording are still pending.

## Deploy and validate

Install Salesforce CLI (`sf`), authenticate to a sandbox/Developer Edition org, then run:

```powershell
sf org login web --instance-url https://login.salesforce.com --alias CloudnestDev --set-default
sf project deploy start --target-org CloudnestDev --manifest manifest/package.xml --test-level RunSpecifiedTests --tests CaseSlaTriggerHandlerTest
sf apex run test --target-org CloudnestDev --tests CaseSlaTriggerHandlerTest --code-coverage --result-format human
```

`Support_SLA_Agent` is assigned to the preview user. To populate the queue, create sample Cases with Product Area set to **Core Platform** or **Integrations**, an open status, and a priority covered by the included SLA policies. Schedule the hourly monitor with `SlaEscalationScheduler.scheduleHourly();` in Execute Anonymous when you are ready to demo automated escalations. See the [developer walkthrough](docs/developer-guide.md), [reviewer explanation](docs/reviewer-explanation.md), [manual setup](docs/manual-setup.md), [acceptance tests](docs/acceptance-tests.md), and [demo script](docs/demo-script.md).

## Source material

- [Provided project titles](https://docs.google.com/spreadsheets/d/1MP8Bep7H--_Oa6U8_wEbZNOd_lfFhw6KSd6yKTDOWcM/edit?usp=sharing)
- [Provided documentation guidelines](https://docs.google.com/document/d/1UnfzleYmCTI9A7TBO6hFZ-s_CsXAZ15y_tF54ZKunrY/edit?usp=sharing)
