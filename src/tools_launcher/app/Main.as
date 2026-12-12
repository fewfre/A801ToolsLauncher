package tools_launcher.app
{
	import ext.ParentApp;

	import flash.display.Bitmap;
	import flash.display.DisplayObject;
	import flash.display.Loader;
	import flash.display.Sprite;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import flash.events.Event;
	import flash.events.KeyboardEvent;
	import flash.net.URLLoader;
	import flash.net.URLRequest;
	import flash.net.navigateToURL;
	import flash.system.LoaderContext;
	import flash.utils.ByteArray;

	import tools_launcher.app.data.ConstantsApp;
	import tools_launcher.app.screens.DevView;
	import tools_launcher.app.screens.OpenedInBrowserPopup;
	import tools_launcher.app.ui.GameButton;
	import tools_launcher.app.ui.LoaderDisplay;
	import tools_launcher.app.ui.ProductButton;
	import tools_launcher.fewfre.display.ButtonBase;
	import tools_launcher.fewfre.display.DisplayWrapper;
	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;
	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.utils.Fewf;
	import tools_launcher.resources.Resource;

	[SWF(backgroundColor="0x6A7495" , width="900" , height="425")]
	public class Main extends Sprite
	{
		// Storage
		private var _loaderDisplay   : LoaderDisplay;
		private var _config          : Object;
		private var _defaultLang     : String;
		private var _swfUrlBase      : String;
		private var _networkProtocol : String;
		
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
			
			Fewf.init(stage, _swfUrlBase, "fewf-a801-tools-launcher");
			_networkProtocol = Fewf.isBrowserLoaded ? "https" : "http"; // We don't want to use https on AIR since it was causing some people issue on W7
			
			stage.align = StageAlign.TOP;
			stage.scaleMode = StageScaleMode.SHOW_ALL;
			stage.frameRate = 16;

			// _loaderDisplay = addChild( new LoaderDisplay({ x:stage.stageWidth * 0.5, y:stage.stageHeight * 0.5 }) ) as LoaderDisplay;
			
			// _startPreload();
			
			_setupI18n();
			_addToolsTray();
			stage.addEventListener(KeyboardEvent.KEY_DOWN, _onKeyDown);
			
			// Use quick app id if there is one
			switch(getQuickAppId()) {
				case ConstantsApp.QUICK_APP_ID_TFM_DRESS: {
					_onTransformiceDressroomChosen(null);
					break;
				}
			}
		}
		
		// private function _startPreload() : void {
		// 	_load([
		// 		_swfUrlBase+"resources/config.json",
		// 	], String( new Date().getTime() ), _onPreloadComplete);
		// }
		
		// private function _onPreloadComplete() : void {
		// 	_config = Fewf.assets.getData("config");
		// 	_defaultLang = _getDefaultLang(_config.languages["default"]);
			
		// 	_startLoad();
		// }
		
		// private function _startLoad() : void {
		// 	var now:Date = new Date();
		// 	var cb = [now.getFullYear(), now.getMonth(), now.getDate(), now.getHours(), now.getMinutes(), now.getSeconds()].join("-");
		// 	var tPacks = [
		// 		_swfUrlBase+"resources/i18n/"+_defaultLang+".json",
		// 		// [_swfUrlBase+"resources/interface.swf", { useCurrentDomain:true }],
		// 		// _swfUrlBase+"resources/flags.swf",
		// 	];
			
		// 	_load(tPacks, cb, _onLoadComplete);
		// }
		
		// private function _onLoadComplete() : void {
		// 	Fewf.i18n.parseFile(_defaultLang, Fewf.assets.getData(_defaultLang));
			
		// 	_loaderDisplay.destroy();
		// 	removeChild( _loaderDisplay );
		// 	_loaderDisplay = null;
			
		// 	// _world = addChild(new World(stage)) as World;
		// 	// loadSwfApplication();
		// 	_addToolsTray();
		// }
		
		private function _setupI18n() : void {
			Fewf.i18n.parseFile("en", {
				defaultFont: "Veranda",
				defaultScale: 1,
				strings: {
					"loading": { text:"Items left to load: {0}" },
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
					"dev_view_title": { "text":"Dev View" }
				}
			});
		}
		
		/***************************
		* Setup Selections
		****************************/
		private var _toolsTray : Sprite;
		private var _openedInBrowserPopup : OpenedInBrowserPopup;
		private function _addToolsTray() : void {
			_toolsTray = addChild(new Sprite()) as Sprite;
			_toolsTray.x = stage.stageWidth * 0.5;
			_toolsTray.y = stage.stageHeight * 0.5;
			
			var btns:Vector.<GameButton>;
			
			// Transformice
			_addToolSection(0, -90, new Resource.transformice(), btns = new <GameButton>[
				_newToolBtn(new Resource.tfmShamanItems(), 1, "Shaman Items", _onTransformiceShamanItemsChosen),
				_newToolBtn(new Resource.tfmDressroom(), 1, "Dressroom", _onTransformiceDressroomChosen, 90),
				_newToolBtn(new Resource.tfmSkillTree(), 1, "Skill Tree Builder", _onTransformiceSkillTreeChosen),
			], 375, 145);
			btns[0].x -= 10;
			btns[2].x += 10;
			btns[1].Text.size = 15;
			btns[2].Text.enableShrinkToAutoFitWidth(-1);
			
			_addTfmHeartButton(btns[1].x + 34, btns[1].y - 55, btns[1].parent as Sprite);
			
			_addTfmDecorationsButton(-150, -162);
			
			// Fortoresse
			_addToolSection(-(200+110-10), 90+25, new Resource.fortoresse(), new <GameButton>[
				_newToolBtn(new Resource.fortDressroom(), 1, "Dressroom", _onFortoresseDressroomChosen),
			], 200);
			
			// Deadmaze
			_addToolSection(0, 90+25, new Resource.deadmaze(), new <GameButton>[
				_newToolBtn(new Resource.dmDressroom(), 0.9, "Dressroom", _onDeadMazeDressroomChosen),
				_newToolBtn(new Resource.dmBestiary(), 0.75, "Bestiary", _onDeadMazeBestiaryChosen),
				_newToolBtn(new Resource.dmTracker(), 1, "Tracker", _onDeadMazeTrackerChosen),
			]);
			
			// Nekodancer
			var tTray:Sprite = _addToolSection(200+110-10, 90+25, new Resource.nekodancer(), new <GameButton>[
				_newToolBtn(new Resource.nekoDressroom(), 0.8, "Dressroom", _onNekodancerDressroomChosen),
			], 200);
			tTray.getChildAt(0).y += 22;
			
			// Add note about /dressing
			new TextBase("").setI18n("official_dressing").move(-315, -100).appendTo(_toolsTray);
			var readMoreLink:TextBase = new TextBase("", { color:0x0000FF }).setI18n("read_more").move(-315, -75).appendTo(_toolsTray);
			readMoreLink.buttonMode = true;
			readMoreLink.mouseChildren = false;
			readMoreLink.addEventListener("click", function():void{
				_openLink("https://atelier801.com/topic?f=5&t=930014");
			});
			
			// Add note about "open on app load"
			var heartExample:DisplayObject = _toolsTray.addChild(new Resource.heartFull());
			heartExample.x = 260;
			heartExample.y = -100;
			new TextBase("").setI18n("open_app_start").setOrigin(0, 0.5).move(heartExample.x + 20 + 3, heartExample.y + (20/2)).appendTo(_toolsTray);
			
			// Add Discord Link
			var tDiscordBtn:GameButton = _newToolBtn(new Resource.discordIcon(), 1, "Discord", _onDiscordClicked, 70);
			_toolsTray.addChild(tDiscordBtn);
			tDiscordBtn.getChildAt(0).y -= 4;
			tDiscordBtn.x = (Fewf.stage.stageWidth*0.5) - 45;
			tDiscordBtn.y = -(Fewf.stage.stageHeight*0.5) + 45;
			
			_openedInBrowserPopup = new OpenedInBrowserPopup({});
			_openedInBrowserPopup.addEventListener(OpenedInBrowserPopup.CLOSE, function():void{
				removeChild(_openedInBrowserPopup);
			});
		}
		
		private function _newToolBtn(img:DisplayObject, scale:Number, text:String, pOnClick:Function, height:int=75) : ProductButton {
			return (new ProductButton(height*1.1, height).setOrigin(0.5).on(ButtonBase.CLICK, pOnClick) as ProductButton).setVisuals(text, img, scale);
		}
		
		private function _addToolSection(x:Number, y:Number, icon:Bitmap, buttons:Vector.<GameButton>, width:int=300,height:int=125) : Sprite {
			var tray:RoundRectangle = new RoundRectangle(width, height).toOrigin(0.5).move(x, y).appendTo(_toolsTray).drawAsTray();
			
			tray.addChild(icon);
			icon.x = -icon.width*0.5;
			icon.y = -height*0.5-icon.height+25;
			
			var spacingX:Number = buttons[0].Width+10;
			var startX:Number = -spacingX*(buttons.length-1)*0.5;
			for(var i:int = 0; i < buttons.length; i++) {
				buttons[i].appendTo(tray.root).move(startX+i*spacingX, 12);
			}
			
			return tray.root;
		}
		
		private function _addTfmHeartButton(pX:Number, pY:Number, pParent:Sprite) : void {
			var tfmDressHeartButton:GameButton = new GameButton(24, 24).move(pX, pY).appendTo(pParent) as GameButton;
			var toggleHeartAsset:Function = function(pFull:Boolean):void{
				tfmDressHeartButton.setImage(pFull ? new Resource.heartFull() : new Resource.heartEmpty());
				tfmDressHeartButton.Image.x += 1;
				tfmDressHeartButton.Image.y -= 0.5;
			};
			toggleHeartAsset(getQuickAppId() == ConstantsApp.QUICK_APP_ID_TFM_DRESS);
			tfmDressHeartButton.on(ButtonBase.CLICK, function(e:Event):void {
				var quickAppId:String = getQuickAppId();
				var on:Boolean = !(quickAppId == ConstantsApp.QUICK_APP_ID_TFM_DRESS); // toggle to opposite
				ConstantsApp.SO_QUICK_APP_ID.set(on ? ConstantsApp.QUICK_APP_ID_TFM_DRESS : null);
				toggleHeartAsset(on);
			});
		}
		
		private function _addTfmDecorationsButton(pX:Number, pY:Number) : void {
			var img:Bitmap = new Resource.tfmDecorations(), scale:Number = 0.75;
			var myObj:Sprite = new Sprite();
			new DisplayWrapper(img).appendTo(myObj).move(-(img.width*scale*0.5+1), -(img.height*scale)).toScale(scale);
			
			var tfmDecorationsBtn:ButtonBase = new ButtonBase().move(pX, pY).appendTo(_toolsTray);
			tfmDecorationsBtn.addChild(myObj);
			tfmDecorationsBtn.addEventListener(ButtonBase.CLICK, _onTransformiceDecorationsChosen);
		}
		
		private function getQuickAppId() : String { return ConstantsApp.SO_QUICK_APP_ID.get(); }
		
		private function _onTransformiceDressroomChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/transformice/dressroom/", "dressroom.swf");
		}
		
		private function _onTransformiceShamanItemsChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/transformice/shaman_items/", "app.swf");
		}
		
		private function _onTransformiceSkillTreeChosen(e:*) : void {
			_openLink("https://projects.fewfre.com/a801/transformice/skill_tree/");
		}
		
		private function _onTransformiceDecorationsChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/transformice/decorations/", "app.swf");
		}
		
		private function _onDeadMazeDressroomChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/deadmaze/dressroom/", "dressroom.swf");
		}
		
		private function _onDeadMazeBestiaryChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/deadmaze/bestiary/", "bestiary.swf");
		}
		
		private function _onDeadMazeTrackerChosen(e:*) : void {
			_openLink("https://projects.fewfre.com/a801/deadmaze/tracker/");
		}
		
		private function _onFortoresseDressroomChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/fortoresse/dressroom/", "dressroom.swf");
		}
		
		private function _onNekodancerDressroomChosen(e:*) : void {
			_doToolChoiceClicked(_networkProtocol+"://projects.fewfre.com/a801/nekodancer/dressroom/", "dressroom.swf");
		}
		
		private function _onDiscordClicked(e:*) : void {
			_openLink("https://discord.gg/DREPH9GqWw");
		}
		
		private function _doToolChoiceClicked(base:String, swf:String) : void {
			removeChild(_toolsTray);
			_loadTool(base+swf, base);
		}
		
		private function _openLink(url:String) : void {
			navigateToURL(new URLRequest(url), "_blank");
			addChild(_openedInBrowserPopup);
		}

		public function reopenSelectionLauncher() : void {
			removeChild(toolLoader);
			_addToolsTray();
		}
		
		/***************************
		* Dev View
		****************************/
		private var _devView : DevView;

		private function _onKeyDown(e:KeyboardEvent) : void {
			// Only while the tools tray is showing, so it doesn't interfere with a loaded tool
			if(e.charCode == 96 && _toolsTray && _toolsTray.parent) { // 96 = `
				_toggleDevView();
			}
		}

		private function _toggleDevView() : void {
			if(_devView && _devView.parent) {
				_closeDevView();
				return;
			}
			if(!_devView) {
				_devView = new DevView().on(DevView.URL_CHOSEN, _onDevViewUrlChosen).on(DevView.CLOSE, function(e:Event):void{ _closeDevView(); });
			}
			_devView.appendTo(this);
		}

		private function _closeDevView() : void {
			if(_devView) _devView.removeSelf();
		}

		private function _onDevViewUrlChosen(e:FewfEvent) : void {
			_closeDevView();
			var tUrl:String = _networkProtocol+"://"+String(e.data);
			var tSplitIndex:int = tUrl.lastIndexOf("/")+1;
			_doToolChoiceClicked(tUrl.substr(0, tSplitIndex), tUrl.substr(tSplitIndex));
		}
		
		/***************************
		* Tool Loader
		****************************/
		private var toolSwfUrl:String;
		private var toolSwfUrlBase:String;
		private var toolUrlLoader:URLLoader;
		private var toolLoader:Loader;

		private function _loadTool(swfUrl:String, base:String) : void {
			toolSwfUrl = swfUrl;
			toolSwfUrlBase = base;
			// initialisationPreChargeur();
			_toolStartLoad();
		}

		// protected function initialisationPreChargeur() : void
		// {
		// 	throw new Error("Cette fonction doit être surchargée.");
		// }// end function

		// protected function chargementEnCours(event:ProgressEvent) : void
		// {
		// 	throw new Error("Cette fonction doit être surchargée.");
		// }// end function

		// protected function finChargement(event:Event) : void
		// {
		// 	throw new Error("Cette fonction doit être surchargée.");
		// }// end function

		private function _toolStartLoad() : void {
			_loaderDisplay = new LoaderDisplay().move(stage.stageWidth * 0.5, stage.stageHeight * 0.5).appendTo(this);
			
			toolUrlLoader = new URLLoader();
			toolUrlLoader.dataFormat = "binary";
			toolUrlLoader.addEventListener("complete", _onToolLoadComplete);
			// toolUrlLoader.addEventListener("progress", chargementEnCours);
			var now:Date = new Date(), cb:String = [ConstantsApp.VERSION, now.getFullYear(), now.getMonth(), now.getDate()].join("-"); // Cache break once a day to be safe
			toolUrlLoader.load(new URLRequest(toolSwfUrl + "?d=" + cb));
		}

		private var _loadedContent:*;
		private function _onToolLoadComplete(event:Event) : void {
			var data:ByteArray = toolUrlLoader.data as ByteArray;
			var ctx:LoaderContext = new LoaderContext();
			ctx.allowCodeImport = true;
			ctx.parameters = { swfUrlBase:toolSwfUrlBase };
			
			// Remove all elements on screen
			while (numChildren) {
				removeChildAt(0);
			}
			_loaderDisplay.appendTo(this); // Re-add loader
			
			try {
				// Add SWF to stage
				toolLoader = new Loader();
				// toolLoader.contentLoaderInfo.addEventListener("complete", finChargement);
				toolLoader.contentLoaderInfo.addEventListener(Event.COMPLETE, function(e:Event):void{
					_loaderDisplay.destroy();
					_loaderDisplay.removeSelf();
					_loaderDisplay = null;
				});
				toolLoader.loadBytes(data, ctx);
				addChild(toolLoader);
			}
			catch(e:*) {}
		}
		
		/***************************
		* Helper Methods
		****************************/
		private function _load(pPacks:Array, pCacheBreaker:String, pCallback:Function) : void {
			Fewf.assets.loadArray(pPacks, { cb:pCacheBreaker }).then(function():void{
				pCallback();
				pCallback = null;
			});
		}
	}
}
