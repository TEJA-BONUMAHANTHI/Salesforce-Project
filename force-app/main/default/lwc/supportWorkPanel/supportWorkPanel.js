import { LightningElement } from 'lwc';
import getMyCases from '@salesforce/apex/SupportWorkController.getMyCases';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
const columns = [{ label: 'New', value: 'New' }, { label: 'Working', value: 'Working' }, { label: 'All open', value: 'All' }];
export default class SupportWorkPanel extends LightningElement {
    cases = []; statusFilter = 'All'; loading = false; errorMessage;
    get statusOptions() { return columns; }
    get hasCases() { return this.cases.length > 0; }
    get empty() { return !this.loading && !this.errorMessage && !this.hasCases; }
    connectedCallback() { this.load(); }
    handleFilter(event) { this.statusFilter = event.detail.value; this.load(); }
    async load() {
        this.loading = true; this.errorMessage = undefined;
        try {
            const rows = await getMyCases({ statusFilter: this.statusFilter });
            this.cases = rows.map((row) => ({ ...row, recordUrl: `/${row.Id}`, resolutionDueLabel: row.Resolution_Due__c ? new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(row.Resolution_Due__c)) : 'Not set' }));
        } catch (error) {
            this.cases = []; this.errorMessage = error?.body?.message || 'Unable to load cases. Check Case access and try again.';
            this.dispatchEvent(new ShowToastEvent({ title: 'Queue unavailable', message: this.errorMessage, variant: 'error' }));
        } finally { this.loading = false; }
    }
    refresh() { this.load(); }
}
