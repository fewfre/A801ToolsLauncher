package tools_launcher.app.screens
{
	import flash.display.Bitmap;
	import flash.display.DisplayObject;
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.net.URLRequest;
	import flash.net.navigateToURL;

	import tools_launcher.app.data.ConstantsApp;
	import tools_launcher.app.data.Holidays;
	import tools_launcher.app.data.Tool;
	import tools_launcher.app.ui.GameButton;
	import tools_launcher.app.ui.ProductButton;
	import tools_launcher.fewfre.display.ButtonBase;
	import tools_launcher.fewfre.display.DisplayWrapper;
	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;
	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.utils.Fewf;
	import tools_launcher.resources.Resource;

	public class ToolsSelectionScreen extends Sprite
	{
		// Constants
		public static const TOOL_CHOSEN : String = "tools_selection_tool_chosen"; // FewfEvent, data = { base:String, swf:String, initialProduct:String (null if none) }

		// Storage
		private var _tray                 : Sprite;
		private var _messagePopup         : MessagePopup;
		private var _tfmShamanItemsBtn    : ProductButton;
		private var _tfmDressroomBtn      : ProductButton;
		private var _currentHoliday       : String;
		private var _quickAppHearts       : Vector.<GameButton> = new <GameButton>[];

		// Constructor
		public function ToolsSelectionScreen() {
			_tray = new Sprite();
			_tray.x = Fewf.stage.stageWidth * 0.5;
			_tray.y = Fewf.stage.stageHeight * 0.5;
			addChild(_tray);

			var tBtns:Vector.<GameButton>;
			_currentHoliday = Holidays.getCurrentHoliday();

			// Transformice
			_addToolSection(0, -90, new Resource.transformice(), tBtns = new <GameButton>[
				_tfmShamanItemsBtn = _newToolBtn(Tool.TFM_SHAMAN_ITEMS, _getTfmShamanItemsImage(_currentHoliday), 1, "Shaman Items"),
				_tfmDressroomBtn = _newToolBtn(Tool.TFM_DRESSROOM, _getTfmDressroomImage(_currentHoliday), 1, "Dressroom", 90),
				_newToolBtn(Tool.TFM_SKILL_TREE, new Resource.tfmSkillTree(), 1, "Skill Tree Builder"),
			], 375, 145);
			tBtns[0].x -= 10;
			tBtns[2].x += 10;
			tBtns[1].Text.size = 15;

			_addQuickAppHeartButton(Tool.TFM_DRESSROOM, tBtns[1]);

			_addTfmDecorationsButton(-150, -162);

			// Fortoresse
			_addToolSection(-(200+110-10), 90+25, new Resource.fortoresse(), new <GameButton>[
				_newToolBtn(Tool.FORT_DRESSROOM, new Resource.fortDressroom(), 1, "Dressroom"),
			], 200);

			// Deadmaze
			_addToolSection(0, 90+25, new Resource.deadmaze(), tBtns = new <GameButton>[
				_newToolBtn(Tool.DM_DRESSROOM, new Resource.dmDressroom(), 0.9, "Dressroom"),
				_newToolBtn(Tool.DM_BESTIARY, new Resource.dmBestiary(), 0.75, "Bestiary"),
				_newToolBtn(Tool.DM_TRACKER, new Resource.dmTracker(), 1, "Tracker"),
			]);
			_addQuickAppHeartButton(Tool.DM_DRESSROOM, tBtns[0]);

			// Nekodancer
			var tNekoTray:Sprite = _addToolSection(200+110-10, 90+25, new Resource.nekodancer(), new <GameButton>[
				_newToolBtn(Tool.NEKO_DRESSROOM, new Resource.nekoDressroom(), 0.8, "Dressroom"),
			], 200);
			tNekoTray.getChildAt(0).y += 22;

			// Add note about /dressing
			TextBase.i18n("official_dressing").move(-315, -100).appendTo(_tray);
			var tReadMoreLink:TextBase = TextBase.i18n("read_more", { color:0x0000FF }).move(-315, -75).appendTo(_tray);
			tReadMoreLink.buttonMode = true;
			tReadMoreLink.mouseChildren = false;
			tReadMoreLink.addEventListener("click", function():void{
				_openLink("https://atelier801.com/topic?f=5&t=930014");
			});

			// Add note about "open on app load"
			var tHeartExample:DisplayObject = _tray.addChild(new Resource.heartFull());
			tHeartExample.x = 260;
			tHeartExample.y = -100;
			TextBase.i18n("open_app_start").setOrigin(0, 0.5).move(tHeartExample.x + 20 + 3, tHeartExample.y + (20/2)).appendTo(_tray);

			// Add Discord Link
			var tDiscordBtn:GameButton = _newProductBtn(new Resource.discordIcon(), 1, "Discord", _onDiscordClicked, 70);
			_tray.addChild(tDiscordBtn);
			tDiscordBtn.getChildAt(0).y -= 4;
			tDiscordBtn.x = (Fewf.stage.stageWidth*0.5) - 45;
			tDiscordBtn.y = -(Fewf.stage.stageHeight*0.5) + 45;

			// Add version in bottom right, which links to the source code
			var tVersionLink:TextBase = new TextBase("v"+ConstantsApp.VERSION, { size:10, alpha:0.6 }).setOrigin(1, 1).move((Fewf.stage.stageWidth*0.5) - 6, (Fewf.stage.stageHeight*0.5) - 4).appendTo(_tray);
			tVersionLink.buttonMode = true;
			tVersionLink.mouseChildren = false;
			tVersionLink.addEventListener("click", function(e:Event):void{ _openLink(ConstantsApp.SOURCE_URL); });

			_messagePopup = new MessagePopup();

			// Screen is reused for the whole session, so re-check holiday visuals each time it's shown
			addEventListener(Event.ADDED_TO_STAGE, _onAddedToStage);
		}
		public function appendTo(pParent:Sprite) : ToolsSelectionScreen { pParent.addChild(this); return this; }
		// Also closes any open popup, so it doesn't show up again the next time this screen is shown
		public function removeSelf(): ToolsSelectionScreen { hideMessage(); if(this.parent){ this.parent.removeChild(this); } return this; }
		public function on(type:String, listener:Function) : ToolsSelectionScreen { this.addEventListener(type, listener); return this; }
		public function off(type:String, listener:Function) : ToolsSelectionScreen { this.removeEventListener(type, listener); return this; }

		/////////////////////////////
		// Public
		/////////////////////////////
		/** Opens the tool saved as the "open on app load" choice, if there is one. Returns true if a tool was chosen. */
		public function chooseQuickAppIfSet() : Boolean {
			var tTool:Tool = _getQuickAppTool();
			if(!tTool || tTool.isWebsite) { return false; }
			_chooseTool(tTool);
			return true;
		}

		/**
		 * Shows a popup over this screen; pDetails is optional untranslated text shown below the message (ex: error text)
		 * If pButtonKey is set, a button with that text is shown; clicking it closes the popup and calls pOnButtonClick()
		 */
		public function showMessage(pKey:String, pDetails:String=null, pButtonKey:String=null, pOnButtonClick:Function=null) : ToolsSelectionScreen {
			_messagePopup.setMessage(pKey, pDetails).setButton(pButtonKey, pOnButtonClick).appendTo(this);
			return this;
		}

		public function hideMessage() : ToolsSelectionScreen {
			_messagePopup.removeSelf();
			return this;
		}

		/////////////////////////////
		// Holidays
		/////////////////////////////
		private function _onAddedToStage(e:Event) : void {
			refreshHolidayVisuals();
		}

		/** Swaps holiday specific images if the current holiday has changed since they were last set */
		public function refreshHolidayVisuals() : void {
			var tCurrentHoliday:String = Holidays.getCurrentHoliday();
			if(tCurrentHoliday == _currentHoliday) { return; }
			_currentHoliday = tCurrentHoliday;
			_tfmDressroomBtn.setProductImage(_getTfmDressroomImage(tCurrentHoliday), 1);
			_tfmShamanItemsBtn.setProductImage(_getTfmShamanItemsImage(tCurrentHoliday), 1);
		}

		private function _getTfmDressroomImage(pHoliday:String) : DisplayObject {
			return pHoliday == Holidays.VALENTINE ? new Resource.tfmDressroom_valentine()
			     : pHoliday == Holidays.EASTER ? new Resource.tfmDressroom_easter()
			     : pHoliday == Holidays.HALLOWEEN ? new Resource.tfmDressroom_halloween()
			     : pHoliday == Holidays.CHRISTMAS ? new Resource.tfmDressroom_christmas()
			     : new Resource.tfmDressroom();
		}

		private function _getTfmShamanItemsImage(pHoliday:String) : DisplayObject {
			return pHoliday == Holidays.VALENTINE ? new Resource.tfmShamanItems_valentine()
			     : pHoliday == Holidays.EASTER ? new Resource.tfmShamanItems_easter()
			     : pHoliday == Holidays.HALLOWEEN ? new Resource.tfmShamanItems_halloween()
			     : pHoliday == Holidays.CHRISTMAS ? new Resource.tfmShamanItems_christmas()
			     : new Resource.tfmShamanItems();
		}

		/////////////////////////////
		// Setup
		/////////////////////////////
		private function _newToolBtn(pTool:Tool, pImage:DisplayObject, pScale:Number, pText:String, pHeight:int=75) : ProductButton {
			return _newProductBtn(pImage, pScale, pText, _onToolClicked, pHeight).setData(pTool) as ProductButton;
		}

		private function _newProductBtn(pImage:DisplayObject, pScale:Number, pText:String, pOnClick:Function, pHeight:int=75) : ProductButton {
			return (new ProductButton(pHeight*1.1, pHeight).setOrigin(0.5).onButtonClick(pOnClick) as ProductButton).setVisuals(pText, pImage, pScale);
		}

		private function _addToolSection(pX:Number, pY:Number, pIcon:Bitmap, pButtons:Vector.<GameButton>, pWidth:int=300, pHeight:int=125) : Sprite {
			var tSection:RoundRectangle = new RoundRectangle(pWidth, pHeight).toOrigin(0.5).move(pX, pY).appendTo(_tray).drawAsTray();

			tSection.addChild(pIcon);
			pIcon.x = -pIcon.width*0.5;
			pIcon.y = -pHeight*0.5-pIcon.height+25;

			var tSpacingX:Number = pButtons[0].Width+10;
			var tStartX:Number = -tSpacingX*(pButtons.length-1)*0.5;
			for(var i:int = 0; i < pButtons.length; i++) {
				pButtons[i].appendTo(tSection.root).move(tStartX+i*tSpacingX, 12);
			}

			return tSection.root;
		}

		// Heart on the top right corner of a tool's button, which sets that tool to open on app load (only one tool can be set at a time)
		private function _addQuickAppHeartButton(pTool:Tool, pToolBtn:GameButton) : void {
			var tHeartButton:GameButton = new GameButton(24, 24)
				.move(pToolBtn.x + pToolBtn.Width*0.5 - 15.5, pToolBtn.y - pToolBtn.Height*0.5 - 10)
				.setData(pTool).onButtonClick(_onQuickAppHeartClicked)
				.appendTo(pToolBtn.parent as Sprite) as GameButton;
			_quickAppHearts.push(tHeartButton);
			_renderQuickAppHeart(tHeartButton);
		}

		private function _onQuickAppHeartClicked(e:Event) : void {
			var tTool:Tool = (e.currentTarget as ButtonBase).data as Tool;
			var tSaveError:Error = null, tPrevValue:* = ConstantsApp.SO_QUICK_APP_ID.get();
			try {
				ConstantsApp.SO_QUICK_APP_ID.set(_getQuickAppTool() == tTool ? null : tTool.value); // Clicking the tool that's already set turns it off
			} catch(err:Error) {
				// Saving to disk can fail (ex: local storage disabled); the setting is only read on app start, so undo the in-memory
				// change (set() already changed it before the save threw) so the hearts keep showing what's actually saved
				ConstantsApp.SO_QUICK_APP_ID.setWithoutSaving(tPrevValue);
				tSaveError = err;
			}
			// Re-render all hearts, since setting one tool unsets any other
			for each(var tHeart:GameButton in _quickAppHearts) { _renderQuickAppHeart(tHeart); }
			if(tSaveError) { showMessage("save_failed", tSaveError.message); }
		}

		private function _renderQuickAppHeart(pHeart:GameButton) : void {
			pHeart.setImage(_getQuickAppTool() == pHeart.data ? new Resource.heartFull() : new Resource.heartEmpty());
			pHeart.Image.x += 1;
			pHeart.Image.y -= 0.5;
		}

		private function _addTfmDecorationsButton(pX:Number, pY:Number) : void {
			var tImage:Bitmap = new Resource.tfmDecorations(), tScale:Number = 0.75;
			var tImageHolder:Sprite = new Sprite();
			new DisplayWrapper(tImage).appendTo(tImageHolder).move(-(tImage.width*tScale*0.5+1), -(tImage.height*tScale)).toScale(tScale);

			var tDecorationsBtn:ButtonBase = new ButtonBase().move(pX, pY).appendTo(_tray);
			tDecorationsBtn.addChild(tImageHolder);
			tDecorationsBtn.setData(Tool.TFM_MAP_DECORATIONS).onButtonClick(_onToolClicked);
		}

		// Returns null if no tool is set to open on app load
		private function _getQuickAppTool() : Tool {
			return Tool.fromValue(ConstantsApp.SO_QUICK_APP_ID.get());
		}

		/////////////////////////////
		// Choices
		/////////////////////////////
		private function _onToolClicked(e:Event) : void {
			_chooseTool((e.currentTarget as ButtonBase).data as Tool);
		}

		private function _onDiscordClicked(e:Event) : void {
			_openLink(ConstantsApp.DISCORD_URL);
		}

		private function _chooseTool(pTool:Tool) : void {
			if(pTool.isWebsite) {
				_openLink("https://"+ConstantsApp.A801_PROJECTS_URL+pTool.path);
				return;
			}
			var tBase:String = Fewf.networkProtocol+"://"+ConstantsApp.A801_PROJECTS_URL+pTool.path;
			dispatchEvent(new FewfEvent(TOOL_CHOSEN, { base:tBase, swf:pTool.swf, initialProduct:pTool.initialProduct }));
		}

		private function _openLink(pUrl:String) : void {
			navigateToURL(new URLRequest(pUrl), "_blank");
			showMessage("OpenedInBrowser");
		}
	}
}
