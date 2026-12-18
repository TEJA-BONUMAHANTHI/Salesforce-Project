@IsTest
private class CaseSlaTriggerHandlerTest {
    private static Case newTicket(String subject, String priority) {
        return new Case(Subject=subject, Status='New', Origin='Web', Priority=priority, Product_Area__c='Core Platform', Impact_Description__c='Multiple customer users cannot access the service');
    }
    @IsTest static void appliesPolicyAndCapturesFirstResponse() {
        Case ticket = newTicket('Login outage', 'High');
        insert ticket;
        ticket = [SELECT First_Response_Due__c, Resolution_Due__c, SLA_State__c, SLA_Cycle__c FROM Case WHERE Id=:ticket.Id];
        System.assertNotEquals(null, ticket.First_Response_Due__c);
        System.assert(Math.abs(ticket.First_Response_Due__c.getTime() - System.now().getTime() - 1800000) < 10000, 'High priority Core Platform response target should be 30 minutes');
        System.assertEquals('On Track', ticket.SLA_State__c);
        ticket.Status = 'Working'; update ticket;
        ticket = [SELECT First_Response_At__c FROM Case WHERE Id=:ticket.Id];
        System.assertNotEquals(null, ticket.First_Response_At__c);
    }
    @IsTest static void rejectsMissingProductArea() {
        Case ticket = newTicket('Missing product area', 'High'); ticket.Product_Area__c=null;
        Database.SaveResult result = Database.insert(ticket, false);
        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors()[0].getMessage().contains('Select a Product Area'));
    }
    @IsTest static void handlesBulkInsertAndPolicyChange() {
        List<Case> tickets = new List<Case>();
        for (Integer i=0; i<200; i++) tickets.add(newTicket('Bulk support ' + i, i < 100 ? 'High' : 'Medium'));
        insert tickets;
        System.assertEquals(200, [SELECT count() FROM Case WHERE Subject LIKE 'Bulk support %']);
        Case one = tickets[0]; one.Priority='Low'; update one;
        one = [SELECT SLA_Cycle__c, First_Response_Due__c FROM Case WHERE Id=:one.Id];
        System.assertEquals(1, one.SLA_Cycle__c);
        System.assertNotEquals(null, one.First_Response_Due__c);
    }
    @IsTest static void reopenStartsNewCycleAndRetainsTargetRules() {
        Case ticket = newTicket('Reopen support request', 'High'); insert ticket;
        update new Case(Id=ticket.Id, Status='Working');
        update new Case(Id=ticket.Id, Status='Closed');
        update new Case(Id=ticket.Id, Status='New');
        ticket = [SELECT SLA_Cycle__c, First_Response_At__c, First_Response_Due__c FROM Case WHERE Id=:ticket.Id];
        System.assertEquals(2, ticket.SLA_Cycle__c);
        System.assertEquals(null, ticket.First_Response_At__c);
        System.assert(ticket.First_Response_Due__c > System.now());
    }
    @IsTest static void batchWritesIdempotentEscalationEvents() {
        Case ticket = newTicket('Needs escalation', 'High'); insert ticket;
        update new Case(Id=ticket.Id, First_Response_Due__c=System.now().addMinutes(-5), Resolution_Due__c=System.now().addMinutes(-1));
        Test.startTest(); Database.executeBatch(new SlaEscalationBatch(), 200); Database.executeBatch(new SlaEscalationBatch(), 200); Test.stopTest();
        System.assertEquals(2, [SELECT count() FROM Ticket_Escalation_Event__c WHERE Case__c=:ticket.Id], 'Repeated batch runs must not duplicate the same response/resolution threshold events');
    }
}
