# Current Source ERD

This diagram reflects the committed source model. Confirm it against Schema Builder after org deployment.

~~~mermaid
erDiagram
  ACCOUNT ||--o{ CONTACT : has
  ACCOUNT ||--o{ CASE : customer
  CONTACT ||--o{ CASE : requester
  CASE ||--o{ TICKET_ESCALATION_EVENT : records
  SLA_POLICY_METADATA ||..o{ CASE : configures

  ACCOUNT {
    Id Id
    Name Name
  }
  CONTACT {
    Id Id
    Id AccountId
    String Email
  }
  CASE {
    Id Id
    Id AccountId
    Id ContactId
    String Subject
    String Status
    String Priority
    String Product_Area__c
    DateTime First_Response_Due__c
    DateTime Resolution_Due__c
    DateTime First_Response_At__c
    String SLA_State__c
    Number SLA_Cycle__c
    Boolean Resolution_Overdue__c
    Number Escalation_Count__c
  }
  TICKET_ESCALATION_EVENT {
    Id Id
    Id Case__c
    String Event_Type__c
    DateTime Event_At__c
    String Reason__c
    String Event_Key__c
    Number SLA_Cycle__c
  }
  SLA_POLICY_METADATA {
    String DeveloperName
    String Product_Area_Key__c
    String Priority_Key__c
    Number First_Response_Minutes__c
    Number Resolution_Minutes__c
    Number Warning_Before_Minutes__c
    String Business_Hours_Name__c
  }
~~~

Case is the standard ticket object. Ticket Escalation Event is custom and can be Master-Detail to Case; the Case supports being the master in this relationship. SLA Policy is configuration data rather than transactional data, so Custom Metadata is proposed; it is not a normal transactional parent-child relationship. Salesforce documents master-detail from custom objects to supported standard objects, including Case: [relationship overview](https://developer.salesforce.com/docs/platform/object-reference/guide/relationships-among-objects.html), [standard-object relationship support](https://developer.salesforce.com/docs/platform/object-reference/guide/sforce-api-objects-custom-objects.html).

The actual ERD must reflect the final field API names and relationship names produced in the org.
