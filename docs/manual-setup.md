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
sf project deploy start --target-org CloudnestDev --manifest manifest/package.xml --test-level RunLocalTests
sf apex run test --target-org CloudnestDev --tests CaseSlaTriggerHandlerTest --code-coverage --result-format human
```

Wait for the deployment command to say success and inspect every compile/test failure. Save the deployment ID, test result, and coverage output for the report. The code was XML-checked locally, but org compilation and test results have not yet been observed from this repository's authoring session.

## 5. Put the LWC on a page (this is the live preview step)

1. In Salesforce Setup, open **Lightning App Builder** and create a **Home Page** (or open an existing Home page).
2. Find **Support SLA Work Queue** in the custom components list and drag it onto the canvas.
3. Save, then **Activate** it and assign it to the app/profile as appropriate.
4. Return to the Salesforce app, open that Home page, and refresh. The component displays visible open Cases; use its status selector and Refresh button.
5. If the component is not listed, verify that deployment included `supportWorkPanel`, then reopen App Builder. If the component reports access errors, assign `Support_SLA_Agent` and confirm the user has access to Case records.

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
