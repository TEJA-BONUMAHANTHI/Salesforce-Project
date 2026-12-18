public with sharing class SlaEscalationBatch implements Database.Batchable<SObject>, Schedulable {
    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([SELECT Id, CaseNumber, Priority, Status, Subject, OwnerId, Product_Area__c, SLA_Cycle__c, SLA_State__c, First_Response_Due__c, First_Response_At__c, Resolution_Due__c FROM Case WHERE IsClosed = false AND Product_Area__c != null]);
    }
    public void execute(Database.BatchableContext context, List<SObject> scope) {
        List<Case> tickets = new List<Case>();
        for (SObject row : scope) tickets.add((Case) row);
        Datetime nowAt = System.now();
        List<Case> updates = new List<Case>();
        List<Ticket_Escalation_Event__c> events = new List<Ticket_Escalation_Event__c>();
        Set<String> keys = new Set<String>();
        for (Case ticket : tickets) {
            SLA_Policy__mdt policy = SlaPolicyProvider.findPolicy(ticket.Product_Area__c, ticket.Priority);
            if (policy == null) continue;
            Integer warning = policy.Warning_Before_Minutes__c.intValue();
            String nextState = 'On Track';
            if (ticket.First_Response_At__c == null && ticket.First_Response_Due__c != null) {
                if (ticket.First_Response_Due__c <= nowAt) {
                    nextState = 'Breached';
                    addEvent(events, keys, ticket, 'Response Breach', ticket.First_Response_Due__c);
                } else if (ticket.First_Response_Due__c <= nowAt.addMinutes(warning)) {
                    nextState = 'At Risk';
                    addEvent(events, keys, ticket, 'Response At Risk', ticket.First_Response_Due__c);
                }
            }
            if (ticket.Resolution_Due__c != null) {
                if (ticket.Resolution_Due__c <= nowAt) {
                    nextState = 'Breached';
                    addEvent(events, keys, ticket, 'Resolution Breach', ticket.Resolution_Due__c);
                } else if (ticket.Resolution_Due__c <= nowAt.addMinutes(warning) && nextState == 'On Track') {
                    nextState = 'At Risk';
                    addEvent(events, keys, ticket, 'Resolution At Risk', ticket.Resolution_Due__c);
                }
            }
            if (ticket.SLA_State__c != nextState) updates.add(new Case(Id = ticket.Id, SLA_State__c = nextState, Resolution_Overdue__c = nextState == 'Breached'));
        }
        if (!events.isEmpty()) Database.insert(events, false);
        if (!updates.isEmpty()) Database.update(updates, false);
    }
    private static void addEvent(List<Ticket_Escalation_Event__c> events, Set<String> keys, Case ticket, String typeName, Datetime dueAt) {
        String key = ticket.Id + ':' + String.valueOf(ticket.SLA_Cycle__c) + ':' + typeName.replace(' ', '_');
        if (keys.contains(key)) return;
        keys.add(key);
        events.add(new Ticket_Escalation_Event__c(Case__c = ticket.Id, Event_Key__c = key, SLA_Cycle__c = ticket.SLA_Cycle__c, Event_Type__c = typeName, Event_At__c = System.now(), Reason__c = 'Deadline: ' + String.valueOf(dueAt)));
    }
    public void finish(Database.BatchableContext context) {}
    public void execute(SchedulableContext context) { Database.executeBatch(new SlaEscalationBatch(), 200); }
}
