package ext
{
	import ext.FancySliderExt;

	import tools_launcher.app.Main;

	/**
	 * @deprecated - This method of sending data to child apps is deprecated in favor of less hacky methods; nothing new should use this and
	 * the features below explain what they have been replaced by - left in launcher so older versions of child apps can still use it
	 */
	public class ParentApp
	{
		private static var _main : Main;
		/**
		 * @deprecated - was only used by `RecentColorsListDisplay` in tools to store `recentColors` so it would follow users across tools in the current session,
		 * tools should instead store data in the global shared object; if it should only last for the current launcher session, save it along with the
		 * `launcherSessionId` parameter passed to the child swf (`loaderInfo.parameters.launcherSessionId`) and ignore saved data whose id doesn't match
		 * (ex: Fewf.sharedObjectGlobal.getData("recent-colors") = { sessionId:launcherSessionId, colors:[] })
		 */
		public static var sharedData : Object = {};
		
		// Prevent garbage collection, since this class is used in child swf, not this swf
		public static function start(main:Main) : String {
			_main = main;
			return "start";
		}
		
		/**
		 * @deprecated - The original purpose of this helper was to get around styles not being applied to Slider on child apps when loaded in AIR app,
		 * but this can be fixed by manually resetting the styles to the slider in the child app (ex: `_slider.setStyle('thumbUpSkin', SliderThumb_upSkin)`)
		 */
		public static function newFancySlider(props:Object) : * {
			return new FancySliderExt(props);
		}
		
		/**
		 * @deprecated - The original purpose of this helper was to allow child apps to reopen the selection launcher as well as know when the feature exists,
		 * but this is now handled by passing the reopenSelectionLauncherSharedEventName parameter to the child app (which lets child know the feature is available),
		 * and then having the child app dispatch a shared event with that name to the parent app when it wants to reopen the selection launcher.
		 */
		public static function reopenSelectionLauncher() : Function {
			return _main.reopenSelectionLauncher;
		}
	}
}
