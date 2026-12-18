# Support Ticket Escalation & SLA Tracking

**Selected title:** Support Ticket Escalation & SLA Tracking  
**Fictional client:** Cloudnest Software  
**Domain:** SaaS & High-Tech

Support tickets can wait too long, breach response targets, or get lost between teams. Cloudnest needs one reliable workflow to capture, prioritize, route, escalate, and report customer issues.

This Salesforce CRM project is based on the supplied 200-title list and project documentation rubric. Implementation will use real support scenarios and trace each feature to a user story and Epic A–I milestone.

## Project status

- [x] Selected an exact title from the provided project-title list.
- [x] Reviewed the supplied documentation rubric.
- [x] Defined the business problem, first-pass scope, and Epic traceability.
- [ ] Confirm the Salesforce org and available licences.
- [ ] Build and capture evidence in the Salesforce org.
- [ ] Complete Apex/LWC source, metadata, and automated tests.
- [ ] Complete screenshots, solution document, and demo recording.
- [ ] Push the reviewed project to GitHub.

## Repository map

- docs/project-charter.md — business context, personas, scope, design decisions.
- docs/epic-traceability.md — realistic user stories mapped to the required Epics.
- force-app/ — Salesforce metadata and source, to be added as implementation starts.
- evidence/ — milestone and test screenshots, organized by Epic.

## Build principles

1. Start from a real support outcome: respond and resolve within a customer-facing target.
2. Reuse standard Case where it fits; add custom data only for a real business concept.
3. Put changeable SLA thresholds in configuration, not hard-coded Apex.
4. Prefer Flow for straightforward orchestration; use bulk-safe Apex where code is justified.
5. Prove access with separate users and System.runAs tests, not just Setup screenshots.
6. Keep a working commit at each completed milestone and record evidence alongside it.

## Implementation notes

Salesforce CLI was not detected in the workspace at project kickoff. We are preparing the design and documentation first; source deployment workflow will be selected after confirming the target org and tooling.

## Source material

- [Provided project titles](https://docs.google.com/spreadsheets/d/1MP8Bep7H--_Oa6U8_wEbZNOd_lfFhw6KSd6yKTDOWcM/edit?usp=sharing)
- [Provided documentation guidelines](https://docs.google.com/document/d/1UnfzleYmCTI9A7TBO6hFZ-s_CsXAZ15y_tF54ZKunrY/edit?usp=sharing)
