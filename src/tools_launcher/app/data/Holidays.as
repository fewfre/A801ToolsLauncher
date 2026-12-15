package tools_launcher.app.data
{
	public class Holidays
	{
		public static const VALENTINE : String = "valentine";
		public static const EASTER    : String = "easter";
		public static const HALLOWEEN : String = "halloween";
		public static const CHRISTMAS : String = "christmas";
		public static const NONE      : String = "none";

		// Dev override (ex: from the dev view); null means the holiday is decided by the date
		private static var _override : String = null;
		public static function get holidayOverride() : String { return _override; }
		/** pHoliday is one of the holiday constants, NONE to force no holiday, or null to go back to using the date */
		public static function setOverride(pHoliday:String) : void { _override = pHoliday; }

		/** Returns the holiday whose theme should currently be shown, or NONE if there isn't one */
		public static function getCurrentHoliday(pDate:Date=null) : String {
			// Override only applies to the current date, so checking a specific date still works as expected
			if(!pDate && _override) { return _override; }
			var tDate:Date = pDate || new Date();
			var tMonth:int = tDate.month, tDay:int = tDate.date;

			if(_isBetween(tMonth, tDay, Month.FEB,  5, Month.FEB, 26)) { return VALENTINE; }
			if(_isAroundEaster(tDate, 10, 5)) { return EASTER; } // 10 days before through 5 days after that year's Easter Sunday
			if(_isBetween(tMonth, tDay, Month.OCT, 20, Month.NOV, 15)) { return HALLOWEEN; }
			if(_isBetween(tMonth, tDay, Month.DEC,  1, Month.JAN,  6)) { return CHRISTMAS; } // Through Epiphany / end of the twelve days of Christmas
			return NONE;
		}

		// Comparisons include their dates (they use >= and <=); if the start is after the end, the range wraps around the new year
		private static function _isBetween(pMonth:int, pDay:int, pStartMonth:int, pStartDay:int, pEndMonth:int, pEndDay:int) : Boolean {
			// month*100+day gives a single number that sorts by date (ex: Feb 5th = 105)
			var tValue:int = pMonth*100 + pDay, tStart:int = pStartMonth*100 + pStartDay, tEnd:int = pEndMonth*100 + pEndDay;
			return tStart <= tEnd ? (tValue >= tStart && tValue <= tEnd) : (tValue >= tStart || tValue <= tEnd);
		}

		// Easter moves every year (Mar 22nd - Apr 25th), so the range is relative to that year's Easter Sunday (both ends count as part of the range)
		private static function _isAroundEaster(pDate:Date, pDaysBefore:int, pDaysAfter:int) : Boolean {
			var tToday:Date = new Date(pDate.fullYear, pDate.month, pDate.date); // strip time of day
			var tEaster:Date = _getEasterSunday(pDate.fullYear);
			var tDaysFromEaster:int = Math.round((tToday.time - tEaster.time) / 86400000); // round since DST can shift the difference by an hour
			return tDaysFromEaster >= -pDaysBefore && tDaysFromEaster <= pDaysAfter;
		}

		// Western (Gregorian) Easter Sunday for the given year, using the anonymous Gregorian algorithm (Meeus/Jones/Butcher)
		// Single letter variable names kept to match the published algorithm, so it's easy to compare against
		// (thanks AI for figuring all this out, yeesh)
		private static function _getEasterSunday(pYear:int) : Date {
			var a:int = pYear % 19, b:int = int(pYear / 100), c:int = pYear % 100;
			var d:int = int(b / 4), e:int = b % 4, f:int = int((b + 8) / 25), g:int = int((b - f + 1) / 3);
			var h:int = (19*a + b - d - g + 15) % 30, i:int = int(c / 4), k:int = c % 4;
			var l:int = (32 + 2*e + 2*i - h - k) % 7, m:int = int((a + 11*h + 22*l) / 451);
			var tMonth:int = int((h + l - 7*m + 114) / 31); // 1-based (3 = March, 4 = April)
			var tDay:int = ((h + l - 7*m + 114) % 31) + 1;
			return new Date(pYear, tMonth - 1, tDay);
		}
	}
}

// 0-based, to match Date.month
class Month
{
	public static const JAN : int = 0;
	public static const FEB : int = 1;
	public static const MAR : int = 2;
	public static const APR : int = 3;
	public static const MAY : int = 4;
	public static const JUN : int = 5;
	public static const JUL : int = 6;
	public static const AUG : int = 7;
	public static const SEP : int = 8;
	public static const OCT : int = 9;
	public static const NOV : int = 10;
	public static const DEC : int = 11;
}
