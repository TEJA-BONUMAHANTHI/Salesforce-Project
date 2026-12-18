public inherited sharing class CaseSlaTriggerHandler {
    private static Boolean running = false;
    public static void beforeSave(List<Case> records, Map<Id, Case> oldMap) {
        SLA_Automation_Control__mdt control = SLA_Automation_Control__mdt.getInstance('Default');
        if (running || (control != null && control.Case_SLA_Enabled__c == false)) return;
        running = true;
        try {
            Datetime nowAt = System.now();
            for (Case ticket : records) {
                Case oldTicket = oldMap == null ? null : oldMap.get(ticket.Id);
                Boolean isNew = oldTicket == null;
                Boolean newCycle = isNew || oldTicket.Status == 'Closed' && ticket.Status != 'Closed';
                Boolean policyChanged = isNew || oldTicket.Product_Area__c != ticket.Product_Area__c || oldTicket.Priority != ticket.Priority;
                Boolean firstActive = isNew && ticket.Status != 'Closed' || oldTicket != null && oldTicket.Status == 'New' && ticket.Status != 'New' && ticket.Status != 'Closed';
                if (ticket.Status == 'Closed') {
                    Boolean missedResolutionTarget = ticket.Resolution_Due__c != null && ticket.Resolution_Due__c <= nowAt;
                    ticket.SLA_State__c = missedResolutionTarget ? 'Breached' : 'Met';
                    ticket.Resolution_Overdue__c = missedResolutionTarget;
                    continue;
                }
                if (String.isBlank(ticket.Product_Area__c)) { ticket.addError('Select a Product Area to start SLA tracking.'); continue; }
                SLA_Policy__mdt policy = SlaPolicyProvider.findPolicy(ticket.Product_Area__c, ticket.Priority);
                if (policy == null) { ticket.addError('No active SLA policy exists for this product area and priority.'); continue; }
                if (newCycle) {
                    ticket.SLA_Cycle__c = isNew ? 1 : (oldTicket.SLA_Cycle__c == null ? 1 : oldTicket.SLA_Cycle__c + 1);
                    ticket.First_Response_At__c = null;
                }
                if (firstActive || policyChanged || newCycle && !isNew) {
                    SlaClock clock = SlaPolicyProvider.clockFor(policy);
                    ticket.First_Response_Due__c = clock.addMinutes(nowAt, policy.First_Response_Minutes__c.intValue(), policy.Business_Hours_Name__c);
                    ticket.Resolution_Due__c = clock.addMinutes(nowAt, policy.Resolution_Minutes__c.intValue(), policy.Business_Hours_Name__c);
                }
                if (oldTicket != null && oldTicket.Status == 'New' && ticket.Status != 'New' && ticket.First_Response_At__c == null) ticket.First_Response_At__c = nowAt;
                Boolean responseBreached = ticket.First_Response_At__c == null && ticket.First_Response_Due__c != null && ticket.First_Response_Due__c <= nowAt;
                Boolean resolutionBreached = ticket.Resolution_Due__c != null && ticket.Resolution_Due__c <= nowAt;
                Boolean responseAtRisk = ticket.First_Response_At__c == null && ticket.First_Response_Due__c != null && ticket.First_Response_Due__c <= nowAt.addMinutes(policy.Warning_Before_Minutes__c.intValue());
                Boolean resolutionAtRisk = ticket.Resolution_Due__c != null && ticket.Resolution_Due__c <= nowAt.addMinutes(policy.Warning_Before_Minutes__c.intValue());
                ticket.SLA_State__c = responseBreached || resolutionBreached ? 'Breached' : responseAtRisk || resolutionAtRisk ? 'At Risk' : 'On Track';
                ticket.Resolution_Overdue__c = resolutionBreached;
            }
        } finally { running = false; }
    }
}
