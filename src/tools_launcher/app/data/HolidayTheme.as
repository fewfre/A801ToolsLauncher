package tools_launcher.app.data
{
	// Colors and effects used to theme the tools selection screen during a holiday
	public class HolidayTheme
	{
		// Particle types, used by HolidayParticles
		public static const PARTICLES_HEARTS : String = "hearts"; // float upward
		public static const PARTICLES_PETALS : String = "petals"; // pastel petals drifting down
		public static const PARTICLES_LEAVES : String = "leaves"; // autumn leaves tumbling down
		public static const PARTICLES_SNOW   : String = "snow";   // snowflakes drifting down

		// Tray decorations, drawn on each tool section
		public static const DECOR_NONE     : String = "none";
		public static const DECOR_SNOW_CAP : String = "snow_cap"; // snow piled along the top edge
		public static const DECOR_COBWEB   : String = "cobweb";   // cobweb in the top left corner

		public static const VALENTINE : HolidayTheme = new HolidayTheme(Holidays.VALENTINE, "holiday_greeting_valentine",
			[0x9E6C86, 0x6E4560], [0x2A1222, 0x46203A], [0xC88AAA, 0x1C0B16, 0x5A3050], 0xFFC2DA, PARTICLES_HEARTS, DECOR_NONE);
		public static const EASTER : HolidayTheme = new HolidayTheme(Holidays.EASTER, "holiday_greeting_easter",
			[0x86A693, 0x5E7F8E], [0x16302A, 0x24493F], [0x9CCCB2, 0x0F1C18, 0x34584C], 0xFFF1A8, PARTICLES_PETALS, DECOR_NONE);
		public static const HALLOWEEN : HolidayTheme = new HolidayTheme(Holidays.HALLOWEEN, "holiday_greeting_halloween",
			[0x5E4A78, 0x2E2440], [0x1E1028, 0x3A1F3F], [0xC98A4A, 0x120A18, 0x4E3052], 0xFFAA55, PARTICLES_LEAVES, DECOR_COBWEB);
		public static const CHRISTMAS : HolidayTheme = new HolidayTheme(Holidays.CHRISTMAS, "holiday_greeting_christmas",
			[0x5A7896, 0x3A4E6E], [0x0F2A1C, 0x1C4430], [0xB8D4E0, 0x0A1A12, 0x2E5A42], 0xFFFFFF, PARTICLES_SNOW, DECOR_SNOW_CAP);

		public static const ALL : Vector.<HolidayTheme> = new <HolidayTheme>[ VALENTINE, EASTER, HALLOWEEN, CHRISTMAS ];

		// Storage
		private var _holiday       : String;
		private var _greetingKey   : String;
		private var _bgGradient    : Array; // [top, bottom]
		private var _trayGradient  : Array; // [top, bottom]
		private var _trayBorders   : Array; // [top left, bottom right, inner]; same order as RoundRectangle.drawGradient3d
		private var _accentColor   : int;   // used for the greeting text
		private var _particles     : String;
		private var _decor         : String;

		// Properties
		public function get holiday() : String { return _holiday; }
		public function get greetingKey() : String { return _greetingKey; }
		public function get bgGradient() : Array { return _bgGradient; }
		public function get trayGradient() : Array { return _trayGradient; }
		public function get trayBorders() : Array { return _trayBorders; }
		public function get accentColor() : int { return _accentColor; }
		public function get particles() : String { return _particles; }
		public function get decor() : String { return _decor; }

		// Constructor
		public function HolidayTheme(pHoliday:String, pGreetingKey:String, pBgGradient:Array, pTrayGradient:Array, pTrayBorders:Array, pAccentColor:int, pParticles:String, pDecor:String) {
			_holiday = pHoliday;
			_greetingKey = pGreetingKey;
			_bgGradient = pBgGradient;
			_trayGradient = pTrayGradient;
			_trayBorders = pTrayBorders;
			_accentColor = pAccentColor;
			_particles = pParticles;
			_decor = pDecor;
		}

		/** Returns the theme for one of the Holidays constants, or null if it has none (ex: Holidays.NONE) */
		public static function fromHoliday(pHoliday:String) : HolidayTheme {
			for each(var tTheme:HolidayTheme in ALL) {
				if(tTheme.holiday == pHoliday) { return tTheme; }
			}
			return null;
		}
	}
}
