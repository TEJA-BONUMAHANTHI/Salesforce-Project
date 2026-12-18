# Manual Setup and Preview (Windows)

## 1. Extract and open

Extract `Salesforce-Project.zip` to a folder such as `C:\Salesforce-Project`. Open that folder in Visual Studio Code. Confirm `sfdx-project.json`, `force-app`, and `manifest` are at the top level (not nested under a second duplicate folder).

## 2. Install/check Salesforce CLI

Install a current Node.js LTS release if `node --version` and `npm --version` do not work. In the VS Code terminal, run:

```powershell
npm install --global @salesforce/cli
sf --version
```

If PowerShell says `sf` is not recognized after installation, close and reopen VS Code so PATH refreshes; check `npm config get prefix` and add its Windows global-command folder to PATH if needed. Do not paste org passwords or tokens in terminal/chat.

## 3. Sign in to the provided Developer Edition

From the folder containing `sfdx-project.json`:

```powershell
sf org login web --instance-url https://login.salesforce.com --alias CloudnestDev --set-default
```

A browser opens Salesforce login. Sign in to the supplied org account yourself. The CLI stores its local authentication in your user profile's `.sf` folder; never commit or share that folder. Verify that the target is right:

```powershell
sf org display --target-org CloudnestDev
```

## 4. Deploy and run Apex tests

```powershell
sf project deploy start --target-org CloudnestDev --manifest manifest/package.xml --test-level RunSpecifiedTests --tests CaseSlaTriggerHandlerTest
sf apex run test --target-org CloudnestDev --tests CaseSlaTriggerHandlerTest --code-coverage --result-format human
```

The implementation was deployed to the supplied Developer Edition org on 2026-12-19. `CaseSlaTriggerHandlerTest` passed 9/9 tests, and the project Apex components met the per-component coverage threshold. The org contains unrelated Apex classes, so the deployment used `RunSpecifiedTests` instead of relying on org-wide average coverage. To deploy into another org, use the commands above and inspect the deployment and test results.

## 5. Put the LWC on a page (this is the live preview step)

The supplied org now has the **Cloudnest Support SLA Home** Lightning page with one **Support SLA Work Queue** component. It is activated as the **Sales** app default; the org-wide Home page default is unchanged. The preview is available at the Salesforce app Home URL. It shows an empty state until open Cases are created.

To reproduce the page in another org:

1. In Salesforce Setup, open **Lightning App Builder** and create a **Home Page**.
2. Find **Support SLA Work Queue** in the custom components list and drag it onto the canvas once.
3. Save, then **Activate** it for the intended Lightning app. Choose an app-specific default when you want to keep the org-wide Home default unchanged.
4. Assign `Support_SLA_Agent` to each intended preview/agent user. It grants Case create/read/edit (no delete), read-only escalation-event access, the SLA field access, and Apex controller access.
5. Open the selected Lightning app's Home tab and refresh. The component lists open Cases visible to that user; use its status selector and Refresh button.
6. If the component is not listed, verify that deployment included `supportWorkPanel`, then reopen App Builder. If the user-mode Case query reports missing fields, check the permission-set assignment and Case field access.

The Salesforce Setup **Apex Classes** page is not the UI preview for an LWC. The project preview is the Lightning page after deployment and activation.

## 6. Create a small demo record

Open the Cases tab and create a synthetic Case with Subject, Status `New`, Origin `Web`, Priority `High`, and Product Area `Core Platform` (or `Integrations`). Save it. The high-priority Core Platform policy sets first-response target to 30 elapsed minutes and resolution target to 240 elapsed minutes. Change Status from `New` to `Working` to see first response timestamp captured. Close the Case to see state `Met`.

To show escalation during a short demo, first put the deadline fields on the Case page layout as an administrator. Edit a synthetic open Case's First Response Due and Resolution Due to past timestamps; then run the batch from Execute Anonymous:

```apex
Database.executeBatch(new SlaEscalationBatch(), 200);
```

Refresh the Case and related Ticket Escalation Events list. The unique event key means rerunning the same batch should not duplicate the same threshold event for that SLA cycle. Do not schedule hourly processing until the interactive test is complete; the helper `SlaEscalationScheduler.scheduleHourly()` creates a persistent org schedule.

## 7. Troubleshooting

- **CLI cannot find project:** run commands from the extracted folder that contains `sfdx-project.json`.
- **Login went to the wrong org:** run `sf org display --target-org CloudnestDev`; log out that alias and repeat login if needed.
- **Apex compile error:** use the exact file/class and line in the deployment output. Do not treat a successful local XML parse as Apex compilation.
- **No Cases in the panel:** create open Cases, confirm sharing/Case access, and select **All open**.
- **Preview pane blank:** confirm deployment success, create/activate the Lightning page, and ensure the component has been added to that page. A Setup page by itself does not render this app.
- **Business Hours deadline expected:** current seed policy rows intentionally leave the name blank, so they use elapsed minutes. Add/activate Business Hours and configure the policy's `Business_Hours_Name__c` before demonstrating business-time deadlines.
