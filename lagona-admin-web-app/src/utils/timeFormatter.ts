/**
 * Time Formatting Utilities for LAGONA Admin Dashboard
 * Converts between 24-hour and 12-hour time formats
 */

/**
 * Converts 24-hour time format to 12-hour format with AM/PM
 * @param time24 - Time in 24-hour format (e.g., "14:30", "09:00")
 * @returns Time in 12-hour format (e.g., "2:30 PM", "9:00 AM")
 */
export function formatTo12Hour(time24: string): string {
  if (!time24) return '';

  // Handle already formatted times or invalid input
  if (time24.includes('AM') || time24.includes('PM')) {
    return time24;
  }

  const [hoursStr, minutesStr] = time24.split(':');
  const hours = parseInt(hoursStr, 10);
  const minutes = minutesStr || '00';

  if (isNaN(hours)) return time24;

  let period = 'AM';
  let displayHours = hours;

  if (hours === 0) {
    displayHours = 12;
  } else if (hours === 12) {
    period = 'PM';
  } else if (hours > 12) {
    displayHours = hours - 12;
    period = 'PM';
  }

  return `${displayHours}:${minutes} ${period}`;
}

/**
 * Converts 12-hour time format to 24-hour format
 * @param time12 - Time in 12-hour format (e.g., "2:30 PM", "9:00 AM")
 * @returns Time in 24-hour format (e.g., "14:30", "09:00")
 */
export function formatTo24Hour(time12: string): string {
  if (!time12) return '';

  // Handle already formatted 24-hour times
  if (!time12.includes('AM') && !time12.includes('PM')) {
    return time12;
  }

  const timeParts = time12.match(/(\d+):(\d+)\s*(AM|PM)/i);
  if (!timeParts) return time12;

  let hours = parseInt(timeParts[1], 10);
  const minutes = timeParts[2];
  const period = timeParts[3].toUpperCase();

  if (period === 'PM' && hours !== 12) {
    hours += 12;
  } else if (period === 'AM' && hours === 12) {
    hours = 0;
  }

  const hoursStr = hours.toString().padStart(2, '0');
  return `${hoursStr}:${minutes}`;
}

/**
 * Formats operating hours for display
 * @param operatingHours - Operating hours object from database
 * @returns Formatted operating hours with 12-hour format
 */
export function formatOperatingHours(operatingHours: any): any {
  if (!operatingHours) return null;

  const formatted: any = {};

  Object.keys(operatingHours).forEach(day => {
    const dayHours = operatingHours[day];
    if (dayHours.is_closed) {
      formatted[day] = {
        ...dayHours,
        displayText: 'Closed'
      };
    } else {
      formatted[day] = {
        ...dayHours,
        displayText: `${formatTo12Hour(dayHours.open || dayHours.open_time)} - ${formatTo12Hour(dayHours.close || dayHours.close_time)}`,
        openDisplay: formatTo12Hour(dayHours.open || dayHours.open_time),
        closeDisplay: formatTo12Hour(dayHours.close || dayHours.close_time)
      };
    }
  });

  return formatted;
}

/**
 * Gets the current day's operating status
 * @param operatingHours - Operating hours object from database
 * @returns Object with isOpen status and next opening time
 */
export function getOperatingStatus(operatingHours: any): { isOpen: boolean; statusText: string; nextOpenTime?: string } {
  if (!operatingHours) {
    return { isOpen: false, statusText: 'Hours not available' };
  }

  const now = new Date();
  const currentDay = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'][now.getDay()];
  const currentTime = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`;

  const todayHours = operatingHours[currentDay];

  if (!todayHours || todayHours.is_closed) {
    // Find next open day
    const days = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    let daysChecked = 0;
    let nextDay = currentDay;
    let nextDayIndex = now.getDay();

    while (daysChecked < 7) {
      nextDayIndex = (nextDayIndex + 1) % 7;
      nextDay = days[nextDayIndex];
      daysChecked++;

      const nextDayHours = operatingHours[nextDay];
      if (nextDayHours && !nextDayHours.is_closed) {
        const dayName = nextDay.charAt(0).toUpperCase() + nextDay.slice(1);
        return {
          isOpen: false,
          statusText: `Closed`,
          nextOpenTime: `Opens ${dayName} at ${formatTo12Hour(nextDayHours.open || nextDayHours.open_time)}`
        };
      }
    }

    return { isOpen: false, statusText: 'Closed' };
  }

  const openTime = todayHours.open || todayHours.open_time;
  const closeTime = todayHours.close || todayHours.close_time;

  if (currentTime >= openTime && currentTime < closeTime) {
    return {
      isOpen: true,
      statusText: `Open until ${formatTo12Hour(closeTime)}`
    };
  } else if (currentTime < openTime) {
    return {
      isOpen: false,
      statusText: `Opens at ${formatTo12Hour(openTime)}`
    };
  } else {
    // After closing time, find next open day
    const days = ['sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday'];
    let nextDayIndex = (now.getDay() + 1) % 7;
    const nextDay = days[nextDayIndex];
    const nextDayHours = operatingHours[nextDay];

    if (nextDayHours && !nextDayHours.is_closed) {
      const dayName = nextDay === days[(now.getDay() + 1) % 7] ? 'Tomorrow' : nextDay.charAt(0).toUpperCase() + nextDay.slice(1);
      return {
        isOpen: false,
        statusText: 'Closed',
        nextOpenTime: `Opens ${dayName} at ${formatTo12Hour(nextDayHours.open || nextDayHours.open_time)}`
      };
    }

    return { isOpen: false, statusText: 'Closed' };
  }
}

/**
 * Validates if a time string is in valid 24-hour format
 * @param time - Time string to validate
 * @returns Boolean indicating if time is valid
 */
export function isValid24HourTime(time: string): boolean {
  const regex = /^([01]\d|2[0-3]):([0-5]\d)$/;
  return regex.test(time);
}

/**
 * Validates if a time string is in valid 12-hour format
 * @param time - Time string to validate
 * @returns Boolean indicating if time is valid
 */
export function isValid12HourTime(time: string): boolean {
  const regex = /^(0?[1-9]|1[0-2]):([0-5]\d)\s*(AM|PM)$/i;
  return regex.test(time);
}