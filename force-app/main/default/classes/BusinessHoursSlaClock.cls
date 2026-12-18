public inherited sharing class BusinessHoursSlaClock implements SlaClock {
    public Datetime addMinutes(Datetime startAt, Integer minutesToAdd, String businessHoursName) {
        if (String.isBlank(businessHoursName)) return new ElapsedTimeSlaClock().addMinutes(startAt, minutesToAdd, null);
        List<BusinessHours> matches = [SELECT Id FROM BusinessHours WHERE Name = :businessHoursName AND IsActive = true LIMIT 1];
        if (matches.isEmpty()) throw new SlaPolicyException('Configured business hours were not found: ' + businessHoursName);
        return BusinessHours.add(matches[0].Id, startAt, minutesToAdd * 60000L);
    }
    public class SlaPolicyException extends Exception {}
}
