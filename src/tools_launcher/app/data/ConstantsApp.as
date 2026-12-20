package tools_launcher.app.data
{
	import tools_launcher.fewfre.data.SharedObjectKeyValueStore;
	import tools_launcher.fewfre.utils.Fewf;

	public class ConstantsApp
	{
		/////////////////////////////
		// General
		/////////////////////////////
		public static const VERSION    : String = "1.2b";
		public static const SOURCE_URL : String = "https://github.com/fewfre/A801ToolsLauncher";
		public static const DISCORD_URL : String = "https://discord.gg/DREPH9GqWw";
		// No protocol, since tool swfs are loaded using Fewf.networkProtocol (ex: "transformice/dressroom/" is appended to get a tool's folder)
		public static const A801_PROJECTS_URL : String = "projects.fewfre.com/a801/";
		
		public static const REOPEN_SELECTION_LAUNCHER_SHARED_EVENT_NAME : String = "fewf_parent_reopen_selection_launcher";
		
		/////////////////////////////
		// Shared Object
		/////////////////////////////
		public static function get SO_QUICK_APP_ID() : SharedObjectKeyValueStore { return Fewf.sharedObject.makeStore('quick-app-id'); }
	}
}
