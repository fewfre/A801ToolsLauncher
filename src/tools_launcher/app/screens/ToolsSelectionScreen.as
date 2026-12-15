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
		public static const TOOL_CHOSEN : String = "tools_selection_tool_chosen"; // FewfEvent, data = { base:String, swf:String }

		// Storage
		private var _tray                 : Sprite;
		private var _messagePopup         : MessagePopup;
		private var _tfmShamanItemsBtn    : ProductButton;
		private var _tfmDressroomBtn      : ProductButton;
		private var _currentHoliday       : String;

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
				_tfmShamanItemsBtn = _newToolBtn(_getTfmShamanItemsImage(_currentHoliday), 1, "Shaman Items", _onTransformiceShamanItemsChosen),
				_tfmDressroomBtn = _newToolBtn(_getTfmDressroomImage(_currentHoliday), 1, "Dressroom", _onTransformiceDressroomChosen, 90),
				_newToolBtn(new Resource.tfmSkillTree(), 1, "Skill Tree Builder", _onTransformiceSkillTreeChosen),
			], 375, 145);
			tBtns[0].x -= 10;
			tBtns[2].x += 10;
			tBtns[1].Text.size = 15;

			_addTfmHeartButton(tBtns[1].x + 34, tBtns[1].y - 55, tBtns[1].parent as Sprite);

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
			var tNekoTray:Sprite = _addToolSection(200+110-10, 90+25, new Resource.nekodancer(), new <GameButton>[
				_newToolBtn(new Resource.nekoDressroom(), 0.8, "Dressroom", _onNekodancerDressroomChosen),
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
			var tDiscordBtn:GameButton = _newToolBtn(new Resource.discordIcon(), 1, "Discord", _onDiscordClicked, 70);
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
			switch(_getQuickAppId()) {
				case ConstantsApp.QUICK_APP_ID_TFM_DRESS: {
					_onTransformiceDressroomChosen(null);
					return true;
				}
			}
			return false;
		}

		/** Shows a popup over this screen; pDetails is optional untranslated text shown below the message (ex: error text) */
		public function showMessage(pKey:String, pDetails:String=null) : ToolsSelectionScreen {
			_messagePopup.setMessage(pKey, pDetails).appendTo(this);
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
		private function _newToolBtn(pImage:DisplayObject, pScale:Number, pText:String, pOnClick:Function, pHeight:int=75) : ProductButton {
			return (new ProductButton(pHeight*1.1, pHeight).setOrigin(0.5).on(ButtonBase.CLICK, pOnClick) as ProductButton).setVisuals(pText, pImage, pScale);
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

		private function _addTfmHeartButton(pX:Number, pY:Number, pParent:Sprite) : void {
			var tHeartButton:GameButton = new GameButton(24, 24).move(pX, pY).appendTo(pParent) as GameButton;
			var tToggleHeartAsset:Function = function(pFull:Boolean):void{
				tHeartButton.setImage(pFull ? new Resource.heartFull() : new Resource.heartEmpty());
				tHeartButton.Image.x += 1;
				tHeartButton.Image.y -= 0.5;
			};
			tToggleHeartAsset(_getQuickAppId() == ConstantsApp.QUICK_APP_ID_TFM_DRESS);
			tHeartButton.on(ButtonBase.CLICK, function(e:Event):void {
				var tOn:Boolean = _getQuickAppId() != ConstantsApp.QUICK_APP_ID_TFM_DRESS; // toggle to opposite
				ConstantsApp.SO_QUICK_APP_ID.set(tOn ? ConstantsApp.QUICK_APP_ID_TFM_DRESS : null);
				tToggleHeartAsset(tOn);
			});
		}

		private function _addTfmDecorationsButton(pX:Number, pY:Number) : void {
			var tImage:Bitmap = new Resource.tfmDecorations(), tScale:Number = 0.75;
			var tImageHolder:Sprite = new Sprite();
			new DisplayWrapper(tImage).appendTo(tImageHolder).move(-(tImage.width*tScale*0.5+1), -(tImage.height*tScale)).toScale(tScale);

			var tDecorationsBtn:ButtonBase = new ButtonBase().move(pX, pY).appendTo(_tray);
			tDecorationsBtn.addChild(tImageHolder);
			tDecorationsBtn.addEventListener(ButtonBase.CLICK, _onTransformiceDecorationsChosen);
		}

		private function _getQuickAppId() : String { return ConstantsApp.SO_QUICK_APP_ID.get(); }

		/////////////////////////////
		// Choices
		/////////////////////////////
		private function _onTransformiceDressroomChosen(e:*) : void {
			_chooseTool("transformice/dressroom/", "dressroom.swf");
		}

		private function _onTransformiceShamanItemsChosen(e:*) : void {
			_chooseTool("transformice/shaman_items/", "app.swf");
		}

		private function _onTransformiceSkillTreeChosen(e:*) : void {
			_openLink("https://"+ConstantsApp.A801_PROJECTS_URL+"transformice/skill_tree/");
		}

		private function _onTransformiceDecorationsChosen(e:*) : void {
			_chooseTool("transformice/decorations/", "app.swf");
		}

		private function _onDeadMazeDressroomChosen(e:*) : void {
			_chooseTool("deadmaze/dressroom/", "dressroom.swf");
		}

		private function _onDeadMazeBestiaryChosen(e:*) : void {
			_chooseTool("deadmaze/bestiary/", "bestiary.swf");
		}

		private function _onDeadMazeTrackerChosen(e:*) : void {
			_openLink("https://"+ConstantsApp.A801_PROJECTS_URL+"deadmaze/tracker/");
		}

		private function _onFortoresseDressroomChosen(e:*) : void {
			_chooseTool("fortoresse/dressroom/", "dressroom.swf");
		}

		private function _onNekodancerDressroomChosen(e:*) : void {
			_chooseTool("nekodancer/dressroom/", "dressroom.swf");
		}

		private function _onDiscordClicked(e:*) : void {
			_openLink("https://discord.gg/DREPH9GqWw");
		}

		// pPath is relative to the a801 projects folder (ex: "transformice/dressroom/")
		private function _chooseTool(pPath:String, pSwf:String) : void {
			var tBase:String = Fewf.networkProtocol+"://"+ConstantsApp.A801_PROJECTS_URL+pPath;
			dispatchEvent(new FewfEvent(TOOL_CHOSEN, { base:tBase, swf:pSwf }));
		}

		private function _openLink(pUrl:String) : void {
			navigateToURL(new URLRequest(pUrl), "_blank");
			showMessage("OpenedInBrowser");
		}
	}
}
