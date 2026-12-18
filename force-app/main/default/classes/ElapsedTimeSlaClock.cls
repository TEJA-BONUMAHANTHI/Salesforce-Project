public inherited sharing class ElapsedTimeSlaClock implements SlaClock {
    public Datetime addMinutes(Datetime startAt, Integer minutesToAdd, String businessHoursName) {
        return startAt.addMinutes(minutesToAdd);
    }
}
