public with sharing class SupportWorkController {
    @AuraEnabled(cacheable=true)
    public static List<Case> getMyCases(String statusFilter) {
        String filterValue = String.isBlank(statusFilter) ? 'Open' : statusFilter;
        if (filterValue == 'All') return [SELECT Id, CaseNumber, Subject, Priority, Status, Product_Area__c, SLA_State__c, First_Response_Due__c, Resolution_Due__c, Owner.Name FROM Case WHERE IsClosed = false WITH USER_MODE ORDER BY Priority DESC, Resolution_Due__c ASC NULLS LAST LIMIT 100];
        return [SELECT Id, CaseNumber, Subject, Priority, Status, Product_Area__c, SLA_State__c, First_Response_Due__c, Resolution_Due__c, Owner.Name FROM Case WHERE IsClosed = false AND Status = :filterValue WITH USER_MODE ORDER BY Priority DESC, Resolution_Due__c ASC NULLS LAST LIMIT 100];
    }
}
