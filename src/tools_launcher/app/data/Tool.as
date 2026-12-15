package tools_launcher.app.data
{
	public class Tool
	{
		// Value is saved as the "open on app load" choice, so don't change existing ones (format matches what older versions saved)
		// Path is relative to ConstantsApp.A801_PROJECTS_URL; tools without a swf are websites, and are opened in the browser instead
		public static const TFM_DRESSROOM : Tool = new Tool("transformice-dressroom", "transformice/dressroom/", "dressroom.swf");
		public static const TFM_SHAMAN_ITEMS : Tool = new Tool("transformice-shaman-items", "transformice/shaman_items/", "app.swf");
		public static const TFM_MAP_DECORATIONS : Tool = new Tool("transformice-map-decorations", "transformice/decorations/", "app.swf");
		public static const TFM_SKILL_TREE : Tool = new Tool("transformice-skill-tree", "transformice/skill_tree/");
		public static const DM_DRESSROOM : Tool = new Tool("deadmaze-dressroom", "deadmaze/dressroom/", "dressroom.swf");
		public static const DM_BESTIARY : Tool = new Tool("deadmaze-bestiary", "deadmaze/bestiary/", "bestiary.swf");
		public static const DM_TRACKER : Tool = new Tool("deadmaze-tracker", "deadmaze/tracker/");
		public static const FORT_DRESSROOM : Tool = new Tool("fortoresse-dressroom", "fortoresse/dressroom/", "dressroom.swf");
		public static const NEKO_DRESSROOM : Tool = new Tool("nekodancer-dressroom", "nekodancer/dressroom/", "dressroom.swf");

		private static const ALL : Vector.<Tool> = new <Tool>[
			TFM_DRESSROOM, TFM_SHAMAN_ITEMS, TFM_MAP_DECORATIONS, TFM_SKILL_TREE,
			DM_DRESSROOM, DM_BESTIARY, DM_TRACKER,
			FORT_DRESSROOM,
			NEKO_DRESSROOM
		];

		// Enum Storage + Constructor
		private var _value: String;
		private var _path: String;
		private var _swf: String;
		function Tool(pValue:String, pPath:String, pSwf:String=null) { _value = pValue; _path = pPath; _swf = pSwf; }

		// Properties
		public function get value() : String { return _value; }
		public function get path() : String { return _path; }
		public function get swf() : String { return _swf; }
		public function get isWebsite() : Boolean { return !_swf; }

		// This is required for proper auto string convertion on `trace`/`Dictionary` and such - enums should always have
		public function toString() : String { return _value.toString(); }

		/** Returns null if there's no tool with that value */
		public static function fromValue(pValue:String) : Tool {
			for each(var tTool:Tool in ALL) {
				if(tTool.value == pValue) { return tTool; }
			}
			return null;
		}
	}
}
