public interface SlaClock {
    Datetime addMinutes(Datetime startAt, Integer minutesToAdd, String businessHoursName);
}
