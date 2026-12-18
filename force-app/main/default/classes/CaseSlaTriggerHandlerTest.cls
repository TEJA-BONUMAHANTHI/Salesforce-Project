@IsTest
private class CaseSlaTriggerHandlerTest {
    private static Case newTicket(String subject, String priority) {
        return new Case(Subject=subject, Status='New', Origin='Web', Priority=priority, Product_Area__c='Core Platform', Impact_Description__c='Multiple customer users cannot access the service');
    }
    private static User createAgentWithPermissionSet() {
        Profile standard = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        String unique = String.valueOf(DateTime.now().getTime());
        User agent = new User(ProfileId=standard.Id, Username='sla.agent.' + unique + '@cloudnest.example', Email='sla.agent@example.invalid', LastName='Support Agent', Alias='slaagent', TimeZoneSidKey='America/Los_Angeles', LocaleSidKey='en_US', EmailEncodingKey='UTF-8', LanguageLocaleKey='en_US');
        System.runAs(new User(Id=UserInfo.getUserId())) {
            insert agent;
            PermissionSet access = [SELECT Id FROM PermissionSet WHERE Name='Support_SLA_Agent' LIMIT 1];
            insert new PermissionSetAssignment(AssigneeId=agent.Id, PermissionSetId=access.Id);
        }
        return agent;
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
    @IsTest static void batchRecordsAtRiskThresholds() {
        Case responseRisk = newTicket('Response nearing target', 'High');
        Case resolutionRisk = newTicket('Resolution nearing target', 'High');
        insert new List<Case>{responseRisk, resolutionRisk};
        update new List<Case>{
            new Case(Id=responseRisk.Id, First_Response_Due__c=System.now().addMinutes(5), Resolution_Due__c=System.now().addHours(3)),
            new Case(Id=resolutionRisk.Id, First_Response_Due__c=System.now().addHours(1), Resolution_Due__c=System.now().addMinutes(5))
        };
        Test.startTest(); Database.executeBatch(new SlaEscalationBatch(), 200); Test.stopTest();
        System.assertEquals(1, [SELECT count() FROM Ticket_Escalation_Event__c WHERE Case__c=:responseRisk.Id AND Event_Type__c='Response At Risk']);
        System.assertEquals(1, [SELECT count() FROM Ticket_Escalation_Event__c WHERE Case__c=:resolutionRisk.Id AND Event_Type__c='Resolution At Risk']);
    }
    @IsTest static void supportQueueFiltersVisibleCases() {
        Case fresh = newTicket('Queue fresh case', 'Medium');
        Case active = newTicket('Queue working case', 'Low'); active.Status='Working';
        insert new List<Case>{fresh, active};
        User agent = createAgentWithPermissionSet();
        update new List<Case>{new Case(Id=fresh.Id, OwnerId=agent.Id), new Case(Id=active.Id, OwnerId=agent.Id)};
        List<Case> allRows;
        List<Case> newRows;
        List<Case> workingRows;
        System.runAs(agent) {
            Test.startTest();
            allRows = SupportWorkController.getMyCases('All');
            newRows = SupportWorkController.getMyCases('New');
            workingRows = SupportWorkController.getMyCases('Working');
            Test.stopTest();
        }
        System.assertEquals(2, allRows.size());
        System.assertEquals(1, newRows.size());
        System.assertEquals(1, workingRows.size());
    }
    @IsTest static void clockStrategiesHandleElapsedBusinessAndMissingHours() {
        Datetime startAt=System.now();
        System.assertEquals(startAt.addMinutes(12), new ElapsedTimeSlaClock().addMinutes(startAt, 12, null));
        System.assertEquals(startAt.addMinutes(12), new BusinessHoursSlaClock().addMinutes(startAt, 12, null));
        SLA_Policy__mdt configured = new SLA_Policy__mdt(Business_Hours_Name__c='Configured Hours');
        System.assert(SlaPolicyProvider.clockFor(configured) instanceof BusinessHoursSlaClock);
        List<BusinessHours> activeHours = [SELECT Name FROM BusinessHours WHERE IsActive=true LIMIT 1];
        if (!activeHours.isEmpty()) System.assertNotEquals(null, new BusinessHoursSlaClock().addMinutes(startAt, 12, activeHours[0].Name));
        try {
            new BusinessHoursSlaClock().addMinutes(startAt, 12, 'Missing Hours For Test');
            System.assert(false, 'Expected an actionable configuration exception');
        } catch (BusinessHoursSlaClock.SlaPolicyException expected) {
            System.assert(expected.getMessage().contains('were not found'));
        }
    }
    @IsTest static void schedulerCreatesHourlyJob() {
        Test.startTest();
        String jobId = SlaEscalationScheduler.scheduleHourly();
        Test.stopTest();
        System.assertNotEquals(null, jobId);
    }
}
