public with sharing class SlaEscalationScheduler {
    public static String scheduleHourly() {
        return System.schedule('Cloudnest SLA Escalation Hourly', '0 0 * * * ?', new SlaEscalationBatch());
    }
}
