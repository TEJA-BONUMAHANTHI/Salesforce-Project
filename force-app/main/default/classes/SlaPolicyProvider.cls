public inherited sharing class SlaPolicyProvider {
    public static SLA_Policy__mdt findPolicy(String productArea, String priority) {
        if (String.isBlank(productArea) || String.isBlank(priority)) return null;
        String productKey = productArea.replace(' ', '');
        return SLA_Policy__mdt.getInstance(productKey + '_' + priority);
    }
    public static SlaClock clockFor(SLA_Policy__mdt policy) {
        return String.isBlank(policy.Business_Hours_Name__c) ? new ElapsedTimeSlaClock() : new BusinessHoursSlaClock();
    }
}
