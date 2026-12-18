package tools_launcher.app
{
	import ext.ParentApp;

	import flash.display.Loader;
	import flash.display.Sprite;
	import flash.display.StageAlign;
	import flash.display.StageQuality;
	import flash.display.StageScaleMode;
	import flash.events.ErrorEvent;
	import flash.events.Event;
	import flash.events.IOErrorEvent;
	import flash.events.KeyboardEvent;
	import flash.events.ProgressEvent;
	import flash.events.SecurityErrorEvent;
	import flash.events.UncaughtErrorEvent;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.system.LoaderContext;
	import flash.utils.ByteArray;
	import flash.utils.setTimeout;

	import tools_launcher.app.data.ConstantsApp;
	import tools_launcher.app.screens.DevView;
	import tools_launcher.app.screens.ToolsSelectionScreen;
	import tools_launcher.app.ui.LoaderDisplay;
	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.utils.Fewf;

	[SWF(backgroundColor="0x6A7495" , width="900" , height="425")]
	public class Main extends Sprite
	{
		// Constants
		// Launcher screen runs smoother for its holiday particles; tools get the frame rate they've always been loaded with
		private static const LAUNCHER_FRAME_RATE : Number = 30;
		private static const TOOL_FRAME_RATE     : Number = 16;

		// Storage
		private var _loaderDisplay   : LoaderDisplay;
		private var _swfUrlBase      : String;
		// Unique per launcher run; passed to tools so they can tell data saved this session apart from older sessions (ex: recent colors)
		private var _sessionId       : String;
		// Last runtime error a tool didn't catch, shown in the dev view (traces are stripped from release builds, so this is the only way to see them there)
		private var _lastToolError   : String;

		// Constructor
		public function Main() {
			super();
			ParentApp.start(this);
			if (stage) {
				this._start();
			} else {
				addEventListener(Event.ADDED_TO_STAGE, this._start);
			}
		}
		
		private function _start(...args:*) : void {
			_swfUrlBase = this.loaderInfo.parameters.swfUrlBase || "";
			_sessionId = "s" + new Date().time;

			Fewf.init(stage, _swfUrlBase, "fewf-a801-tools-launcher");
			
			_applyStageSettings();

			_setupI18n();
			_showToolsScreen();
			stage.addEventListener(KeyboardEvent.KEY_DOWN, _onKeyDown);
			
			// Use quick app id if there is one
			_toolsScreen.chooseQuickAppIfSet();
		}
		
		private function _setupI18n() : void {
			Fewf.i18n.parseFile("en", {
				defaultFont: "Times New Roman", // Was misspelled "Veranda" (Verdana), which Flash rendered using its fallback font (Times New Roman); kept as-is so the look stays the same
				defaultScale: 1,
				strings: {
					"loading": { text:"Loading..." },
					"loading_finished": { text:"Loading complete. Initializing..." },
					"Dressroom": { "text":"Dressroom" },
					"Shaman Items": { "text":"Shaman Items" },
					"Skill Tree Builder": { "text":"Skill Tree Builder" },
					"Bestiary": { "text":"Bestiary" },
					"Tracker": { "text":"Tracker" },
					"official_dressing": { "text":"Transformice now has an official dressroom!\nUse the command /dressing in-game to open it." },
					"read_more": { "text":"Read more" },
					"Discord": { "text":"Discord" },
					"open_app_start": { "text":"= open on app load" },
					"OpenedInBrowser": { "text":"Link opened in web browser" },
					"tool_load_failed": { "text":"Failed to load tool; please try again later." },
					"save_failed": { "text":"Couldn't save setting; local storage may be disabled." },
					"retry": { "text":"Retry" },
					"cancel": { "text":"Cancel" },
					"dev_view_title": { "text":"Dev View" },
					"holiday_greeting_valentine": { "text":"Spread the love this Valentine's Day!" },
					"holiday_greeting_easter": { "text":"Hoppy Easter! Happy egg hunting!" },
					"holiday_greeting_halloween": { "text":"Have a spooky Halloween!" },
					"holiday_greeting_christmas": { "text":"Stay cozy, and happy holidays!" }
				}
			});
		}
		
		/////////////////////////////
		// Tools Selection Screen
		/////////////////////////////
		private var _toolsScreen : ToolsSelectionScreen;
		
		// Built once and re-added, so it isn't rebuilt every time a tool is closed
		private function _showToolsScreen() : void {
			if(!_toolsScreen) {
				_toolsScreen = new ToolsSelectionScreen().on(ToolsSelectionScreen.TOOL_CHOSEN, _onToolChosen);
			}
			_toolsScreen.appendTo(this);
			_resetKeyboardFocus(); // Focus may have been on a tool button, or inside the tool that was just closed
			_updateFrameRate();
		}
		
		private function _onToolChosen(e:FewfEvent) : void {
			_doToolChoiceClicked(e.data.base, e.data.swf, e.data.initialProduct);
		}
		
		private function _doToolChoiceClicked(pBase:String, pSwf:String, pInitialProduct:String=null) : void {
			if(_toolsScreen) _toolsScreen.removeSelf();
			_resetKeyboardFocus(); // Clicked tool button was just removed, so keyboard input would otherwise not reach the loaded tool
			_loadTool(pBase+pSwf, pBase, pInitialProduct);
		}
		
		/////////////////////////////
		// Dev View
		/////////////////////////////
		private var _devView : DevView;

		private function _onKeyDown(e:KeyboardEvent) : void {
			// Only while the tools selection screen is showing, so it doesn't interfere with a loaded tool
			if(e.charCode == 96 && _toolsScreen && _toolsScreen.parent) { // 96 = `
				_toggleDevView();
			}
		}

		private function _toggleDevView() : void {
			if(_devView && _devView.parent) {
				_closeDevView();
				return;
			}
			if(!_devView) {
				_devView = new DevView().on(DevView.URL_CHOSEN, _onDevViewUrlChosen).on(DevView.CLOSE, function(e:Event):void{ _closeDevView(); })
					.on(DevView.HOLIDAY_CHANGED, _onDevViewHolidayChanged);
			}
			_devView.setLastToolError(_lastToolError).appendTo(this);
		}

		private function _closeDevView() : void {
			if(_devView) _devView.removeSelf();
			_resetKeyboardFocus();
		}

		private function _onDevViewHolidayChanged(e:Event) : void {
			_closeDevView();
			if(_toolsScreen) _toolsScreen.refreshHolidayVisuals();
		}

		// Clicking a button gives it keyboard focus; if it's then removed from the stage, key presses stop reaching
		// the stage KEY_DOWN listener (ex: the ` dev view toggle) until the user clicks again, so hand focus back to the stage
		private function _resetKeyboardFocus() : void {
			if(stage) stage.focus = stage;
		}

		private function _onDevViewUrlChosen(e:FewfEvent) : void {
			_closeDevView();
			var tUrl:String = Fewf.networkProtocol+"://"+String(e.data);
			var tSplitIndex:int = tUrl.lastIndexOf("/")+1;
			_doToolChoiceClicked(tUrl.substr(0, tSplitIndex), tUrl.substr(tSplitIndex));
		}
		
		/////////////////////////////
		// Tool Loader
		/////////////////////////////
		private var _toolSwfUrl     : String;
		private var _toolSwfUrlBase : String;
		private var _toolInitialProduct : String;
		private var _toolUrlLoader  : URLLoader;
		private var _toolLoader     : Loader;

		private function _loadTool(pSwfUrl:String, pBase:String, pInitialProduct:String=null) : void {
			_toolSwfUrl = pSwfUrl;
			_toolSwfUrlBase = pBase;
			_toolInitialProduct = pInitialProduct;
			_updateFrameRate(); // Tools screen is always removed before a tool loads, so this drops back to the tool frame rate
			_toolStartLoad();
		}

		private function _toolStartLoad() : void {
			_loaderDisplay = new LoaderDisplay().move(stage.stageWidth * 0.5, stage.stageHeight * 0.5).appendTo(this)
				.on(LoaderDisplay.CANCEL, _onToolLoadCancelled);
			
			_toolUrlLoader = new URLLoader();
			_toolUrlLoader.dataFormat = "binary";
			_toolUrlLoader.addEventListener("complete", _onToolLoadComplete);
			_toolUrlLoader.addEventListener(IOErrorEvent.IO_ERROR, _onToolLoadFailed);
			_toolUrlLoader.addEventListener(SecurityErrorEvent.SECURITY_ERROR, _onToolLoadFailed);
			_toolUrlLoader.addEventListener(ProgressEvent.PROGRESS, _onToolLoadProgress);
			var tNow:Date = new Date(), tCacheBreak:String = [ConstantsApp.VERSION, tNow.getFullYear(), tNow.getMonth(), tNow.getDate()].join("-"); // Cache break once a day to be safe
			// Dev view's cache buster makes every load unique instead, so a tool uploaded earlier today isn't served from the cache
			if(_devView && _devView.cacheBusterEnabled) { tCacheBreak += "-" + tNow.time; }
			_toolUrlLoader.load(new URLRequest(_toolSwfUrl + "?d=" + tCacheBreak));
		}

		private function _onToolLoadProgress(e:ProgressEvent) : void {
			if(_loaderDisplay) _loaderDisplay.setProgress(e.bytesLoaded, e.bytesTotal);
		}

		private function _onToolLoadComplete(e:Event) : void {
			var tData:ByteArray = _toolUrlLoader.data as ByteArray;
			_stopToolDownload();
			var tContext:LoaderContext = new LoaderContext();
			tContext.allowCodeImport = true;
			tContext.parameters = {
				swfUrlBase: _toolSwfUrlBase,
				reopenSelectionLauncherSharedEventName: ConstantsApp.REOPEN_SELECTION_LAUNCHER_SHARED_EVENT_NAME,
				launcherSessionId: _sessionId
			};
			// Lets tools that have multiple parts (ex: the showroom) know which one to open on; only set when there is one, since parameters must be strings
			if(_toolInitialProduct) { tContext.parameters.initialProduct = _toolInitialProduct; }
			
			// Remove all elements on screen
			while (numChildren) {
				removeChildAt(0);
			}
			if(_loaderDisplay) _loaderDisplay.setFinished().appendTo(this); // Re-add loader; download is done, swf is now initializing
			
			try {
				// Add SWF to stage
				_toolLoader = new Loader();
				_toolLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, _onToolSwfInitialized);
				_toolLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, _onToolLoadFailed);
				_toolLoader.uncaughtErrorEvents.addEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, _onToolUncaughtError);
				// Shared events can be triggered by the child tool
				_toolLoader.contentLoaderInfo.sharedEvents.addEventListener(ConstantsApp.REOPEN_SELECTION_LAUNCHER_SHARED_EVENT_NAME, onReopenSelectionLauncher);
				_toolLoader.loadBytes(tData, tContext);
				addChild(_toolLoader);
			}
			catch(err:*) {
				_onToolLoadFailed(err);
			}
		}

		// Download or swf load failed; go back to the tools selection screen (with an error popup) instead of leaving the loader up forever
		// pError is either an ErrorEvent (IOErrorEvent / SecurityErrorEvent) or a thrown Error
		private function _onToolLoadFailed(pError:*) : void {
			var tDetails:String = pError is ErrorEvent ? (pError as ErrorEvent).text : pError is Error ? (pError as Error).message : String(pError);
			trace("[Main](_onToolLoadFailed) Failed to load tool '"+_toolSwfUrl+"': "+pError);
			_stopToolDownload();
			_removeLoaderDisplay();
			_unloadTool();
			if(!_toolsScreen || !_toolsScreen.parent) { _showToolsScreen(); }
			// URLLoader errors already include the url in their text, so only add it when it's missing
			if(tDetails.indexOf(_toolSwfUrl) == -1) { tDetails = _toolSwfUrl+"\n"+tDetails; }
			_toolsScreen.showMessage("tool_load_failed", tDetails, "retry", _retryToolLoad);
		}

		private function _onToolSwfInitialized(e:Event) : void {
			_removeLoaderDisplay();
		}

		private function _retryToolLoad() : void {
			if(_toolsScreen) _toolsScreen.removeSelf();
			_resetKeyboardFocus();
			_loadTool(_toolSwfUrl, _toolSwfUrlBase, _toolInitialProduct);
		}

		// User clicked cancel on the loader display, either while downloading or while the swf is initializing
		private function _onToolLoadCancelled(e:Event) : void {
			_stopToolDownload();
			_removeLoaderDisplay();
			_unloadTool();
			_showToolsScreen();
		}

		// Stops the tool download if it's still going, and makes sure its events can no longer fire
		private function _stopToolDownload() : void {
			if(!_toolUrlLoader) { return; }
			_toolUrlLoader.removeEventListener("complete", _onToolLoadComplete);
			_toolUrlLoader.removeEventListener(IOErrorEvent.IO_ERROR, _onToolLoadFailed);
			_toolUrlLoader.removeEventListener(SecurityErrorEvent.SECURITY_ERROR, _onToolLoadFailed);
			_toolUrlLoader.removeEventListener(ProgressEvent.PROGRESS, _onToolLoadProgress);
			try { _toolUrlLoader.close(); } catch(err:Error) {} // Throws if no download is open (ex: it already finished)
			_toolUrlLoader = null;
		}

		// Runtime errors the tool itself didn't catch; otherwise these are silently ignored outside the debug player (ex: in the AIR app)
		// Only traced, not shown to the user, since the tool covers the launcher's screen and many errors don't stop the tool from working
		// (preventDefault isn't called, so the debug player still shows its usual error dialog)
		private function _onToolUncaughtError(e:UncaughtErrorEvent) : void {
			var tError:* = e.error;
			var tDetails:String = tError is Error ? (tError as Error).getStackTrace() || (tError as Error).message
			                    : tError is ErrorEvent ? (tError as ErrorEvent).text
			                    : String(tError);
			trace("[Main](_onToolUncaughtError) Uncaught error in tool '"+_toolSwfUrl+"': "+tDetails);
			_lastToolError = _toolSwfUrl+"\n"+tDetails;
		}

		// Fully unloads the current tool, so it stops running and can't dispatch shared events anymore
		private function _unloadTool() : void {
			if(!_toolLoader) { return; }
			_toolLoader.contentLoaderInfo.sharedEvents.removeEventListener(ConstantsApp.REOPEN_SELECTION_LAUNCHER_SHARED_EVENT_NAME, onReopenSelectionLauncher);
			_toolLoader.contentLoaderInfo.removeEventListener(Event.COMPLETE, _onToolSwfInitialized);
			_toolLoader.contentLoaderInfo.removeEventListener(IOErrorEvent.IO_ERROR, _onToolLoadFailed);
			_toolLoader.uncaughtErrorEvents.removeEventListener(UncaughtErrorEvent.UNCAUGHT_ERROR, _onToolUncaughtError);
			if(_toolLoader.parent) { _toolLoader.parent.removeChild(_toolLoader); }
			// Deferred since this can be called from inside the tool's own dispatchEvent, and its code may still run after it returns
			// (stage settings are re-applied after the unload for the same reason, so the tool can't change them again afterwards)
			var tLoader:Loader = _toolLoader;
			setTimeout(function():void{
				tLoader.unloadAndStop();
				_applyStageSettings(); // Tool may have changed these
			}, 0);
			_toolLoader = null;
		}

		/////////////////////////////
		// Stage
		/////////////////////////////
		// Tools share the stage with the launcher and can change these, so they're re-applied whenever a tool is closed
		private function _applyStageSettings() : void {
			stage.align = StageAlign.TOP;
			stage.scaleMode = StageScaleMode.SHOW_ALL;
			_updateFrameRate();
			stage.quality = StageQuality.HIGH; // Flash's default; set explicitly since tools can change it (ex: BEST while taking screenshots)
		}

		private function _updateFrameRate() : void {
			stage.frameRate = _toolsScreen && _toolsScreen.parent ? LAUNCHER_FRAME_RATE : TOOL_FRAME_RATE;
		}

		private function _removeLoaderDisplay() : void {
			if(!_loaderDisplay) { return; }
			_loaderDisplay.removeSelf().destroy();
			_loaderDisplay = null;
		}

		public function reopenSelectionLauncher() : void {
			// Ignore repeat calls (ex: double clicked back button) once the tool is already closed
			if(!_toolLoader || _toolLoader.parent != this) { return; }
			_removeLoaderDisplay(); // In case tool closed itself before it finished loading (its COMPLETE listener won't fire after unload)
			_unloadTool();
			_showToolsScreen();
		}
		public function onReopenSelectionLauncher(e:Event) : void {
			// Only the currently open tool is allowed to close itself
			if(!_toolLoader || e.currentTarget != _toolLoader.contentLoaderInfo.sharedEvents) { return; }
			reopenSelectionLauncher();
		}
	}
}
