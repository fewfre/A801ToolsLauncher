package tools_launcher.app.screens
{
	import flash.display.Bitmap;
	import flash.display.DisplayObject;
	import flash.display.GradientType;
	import flash.display.Graphics;
	import flash.display.Shape;
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.filters.GlowFilter;
	import flash.geom.Matrix;
	import flash.net.URLRequest;
	import flash.net.navigateToURL;

	import tools_launcher.app.data.ConstantsApp;
	import tools_launcher.app.data.HolidayTheme;
	import tools_launcher.app.data.Holidays;
	import tools_launcher.app.data.Tool;
	import tools_launcher.app.ui.GameButton;
	import tools_launcher.app.ui.HolidayParticles;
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

		// Storage - holiday theme
		private var _holidayBackground    : Shape;
		private var _holidayParticles     : HolidayParticles;
		private var _holidayGreeting      : TextBase;
		private var _sections             : Vector.<RoundRectangle> = new <RoundRectangle>[];
		private var _sectionIcons         : Vector.<DisplayObject> = new <DisplayObject>[]; // game logo of each section, same order as _sections
		private var _sectionDecors        : Vector.<Shape> = new <Shape>[];

		// Constructor
		public function ToolsSelectionScreen() {
			_tray = new Sprite();
			_tray.x = Fewf.stage.stageWidth * 0.5;
			_tray.y = Fewf.stage.stageHeight * 0.5;
			addChild(_tray);

			// Holiday background/particles go first so they're behind everything else
			_holidayBackground = _tray.addChild(new Shape()) as Shape;
			_holidayParticles = new HolidayParticles(Fewf.stage.stageWidth, Fewf.stage.stageHeight).appendTo(_tray);

			var tBtns:Vector.<GameButton>;
			_currentHoliday = Holidays.getCurrentHoliday();

			// Transformice
			var tTfmTray:Sprite = _addToolSection(0, -90, new Resource.transformice(), tBtns = new <GameButton>[
				_tfmShamanItemsBtn = _newToolBtn(Tool.TFM_SHAMAN_ITEMS, _getTfmShamanItemsImage(_currentHoliday), 1, "Shaman Items"),
				_tfmDressroomBtn = _newToolBtn(Tool.TFM_DRESSROOM, _getTfmDressroomImage(_currentHoliday), 1, "Dressroom", 90),
				_newToolBtn(Tool.TFM_SKILL_TREE, new Resource.tfmSkillTree(), 1, "Skill Tree Builder"),
			], 375, 145);
			tBtns[0].x -= 10;
			tBtns[2].x += 10;
			tBtns[1].Text.size = 15;

			_addQuickAppHeartButton(Tool.TFM_DRESSROOM, tBtns[1]);

			_addTfmDecorationsButton(-150, -162, tTfmTray);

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

			// Holiday greeting along the bottom; key/color are set by _applyHolidayTheme
			_holidayGreeting = new TextBase("", { size:14, bold:true }).move(0, (Fewf.stage.stageHeight*0.5) - 17).appendTo(_tray);
			_holidayGreeting.filters = [new GlowFilter(0x000000, 0.6, 4, 4, 2)];
			_applyHolidayTheme(_currentHoliday);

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

		/** Swaps holiday specific images/theme if the current holiday has changed since they were last set */
		public function refreshHolidayVisuals() : void {
			var tCurrentHoliday:String = Holidays.getCurrentHoliday();
			if(tCurrentHoliday == _currentHoliday) { return; }
			_currentHoliday = tCurrentHoliday;
			_tfmDressroomBtn.setProductImage(_getTfmDressroomImage(tCurrentHoliday), 1);
			_tfmShamanItemsBtn.setProductImage(_getTfmShamanItemsImage(tCurrentHoliday), 1);
			_applyHolidayTheme(tCurrentHoliday);
		}

		// Background, tray colors, tray decorations, particles, and greeting; with no theme everything goes back to the normal look
		private function _applyHolidayTheme(pHoliday:String) : void {
			var tTheme:HolidayTheme = HolidayTheme.fromHoliday(pHoliday);

			_drawHolidayBackground(tTheme);
			_holidayParticles.setTheme(tTheme);

			// Remove old decorations first, since they're rebuilt for the new theme (and are randomized)
			for each(var tOldDecor:Shape in _sectionDecors) { tOldDecor.parent.removeChild(tOldDecor); }
			_sectionDecors.length = 0;
			for(var i:int = 0; i < _sections.length; i++) {
				var tSection:RoundRectangle = _sections[i];
				if(tTheme) {
					tSection.toRadius(15).drawGradient3d(tTheme.trayGradient, tTheme.trayBorders[0], tTheme.trayBorders[1], tTheme.trayBorders[2]);
				} else {
					tSection.drawAsTray();
				}
				var tDecor:Shape = tTheme ? _newSectionDecor(tSection, tTheme.decor) : null;
				if(tDecor) {
					// Right below the game logo, so it's above the tray background (and anything placed under the logo, like the
					// decorations bush) but below the logo and buttons
					tSection.root.addChildAt(tDecor, tSection.root.getChildIndex(_sectionIcons[i]));
					_sectionDecors.push(tDecor);
				}
			}

			_holidayGreeting.visible = tTheme != null;
			if(tTheme) {
				_holidayGreeting.setI18n(tTheme.greetingKey);
				_holidayGreeting.color = tTheme.accentColor;
			}
		}

		private function _drawHolidayBackground(pTheme:HolidayTheme) : void {
			var tGraphics:Graphics = _holidayBackground.graphics;
			tGraphics.clear();
			if(!pTheme) { return; } // Stage's own background color is the normal look

			var tWidth:Number = Fewf.stage.stageWidth, tHeight:Number = Fewf.stage.stageHeight;
			var tMatrix:Matrix = new Matrix();
			tMatrix.createGradientBox(tWidth, tHeight, Math.PI/2, -tWidth*0.5, -tHeight*0.5);
			tGraphics.beginGradientFill(GradientType.LINEAR, pTheme.bgGradient, [1, 1], [0, 0xFF], tMatrix);
			// Drawn well past the stage edges, so any letterboxing (stage scale mode is SHOW_ALL) is covered too; the gradient's end colors fill the extra space
			var tPadding:Number = 1000;
			tGraphics.drawRect(-tWidth*0.5 - tPadding, -tHeight*0.5 - tPadding, tWidth + tPadding*2, tHeight + tPadding*2);
			tGraphics.endFill();
		}

		// Returns null if pDecor doesn't draw anything
		private function _newSectionDecor(pSection:RoundRectangle, pDecor:String) : Shape {
			var tLeft:Number = -pSection.width*0.5, tTop:Number = -pSection.height*0.5, tRight:Number = pSection.width*0.5;
			var tDecor:Shape = new Shape(), tGraphics:Graphics = tDecor.graphics;

			switch(pDecor) {
				case HolidayTheme.DECOR_SNOW_CAP: {
					// Snow piled on the top edge, with a lumpy underside hanging over the edge; drawn twice so the shaded copy below gives it some depth
					var tSnowLeft:Number = tLeft + 6, tSnowRight:Number = tRight - 8, tEdgeY:Number = tTop + 1;
					var tBumpPoints:Array = [], xx:Number = tSnowLeft;
					while(xx < tSnowRight) {
						var tStep:Number = Math.min(14 + Math.random()*12, tSnowRight - xx);
						tBumpPoints.push({ x:xx + tStep, depth:3 + Math.random()*4 });
						xx += tStep;
					}
					_drawSnowCap(tGraphics, 0xBCD3E0, tSnowLeft, tSnowRight, tEdgeY + 1.5, tBumpPoints);
					_drawSnowCap(tGraphics, 0xFFFFFF, tSnowLeft, tSnowRight, tEdgeY, tBumpPoints);
					break;
				}
				case HolidayTheme.DECOR_COBWEB: {
					// Cobweb in the top left corner: lines fanning out from the corner, with sagging threads between them
					var tCornerX:Number = tLeft + 2, tCornerY:Number = tTop + 2, tLength:Number = 34;
					var tAngles:Array = [0, 22.5, 45, 67.5, 90], tRings:Array = [9, 17, 25, 32];
					tGraphics.lineStyle(1, 0xFFFFFF, 0.3);
					for each(var tAngle:Number in tAngles) {
						tGraphics.moveTo(tCornerX, tCornerY);
						tGraphics.lineTo(tCornerX + Math.cos(tAngle*Math.PI/180)*tLength, tCornerY + Math.sin(tAngle*Math.PI/180)*tLength);
					}
					for each(var tRing:Number in tRings) {
						for(var i:int = 0; i < tAngles.length-1; i++) {
							var tA1:Number = tAngles[i]*Math.PI/180, tA2:Number = tAngles[i+1]*Math.PI/180, tMid:Number = (tA1+tA2)*0.5;
							tGraphics.moveTo(tCornerX + Math.cos(tA1)*tRing, tCornerY + Math.sin(tA1)*tRing);
							// Control point is pulled toward the corner so the thread sags
							tGraphics.curveTo(tCornerX + Math.cos(tMid)*tRing*0.8, tCornerY + Math.sin(tMid)*tRing*0.8, tCornerX + Math.cos(tA2)*tRing, tCornerY + Math.sin(tA2)*tRing);
						}
					}
					break;
				}
				default: return null;
			}
			return tDecor;
		}

		// pBumpPoints: { x, depth } for where each bump along the underside ends, and how far it hangs below pEdgeY
		private function _drawSnowCap(pGraphics:Graphics, pColor:int, pLeft:Number, pRight:Number, pEdgeY:Number, pBumpPoints:Array) : void {
			pGraphics.beginFill(pColor);
			pGraphics.moveTo(pLeft, pEdgeY);
			var tPrevX:Number = pLeft;
			for each(var tPoint:Object in pBumpPoints) {
				pGraphics.curveTo((tPrevX + tPoint.x)*0.5, pEdgeY + tPoint.depth*2, tPoint.x, pEdgeY);
				tPrevX = tPoint.x;
			}
			// Mound on top of the edge, back to the start
			pGraphics.lineTo(pRight, pEdgeY - 2);
			pGraphics.curveTo((pLeft + pRight)*0.5, pEdgeY - 8, pLeft, pEdgeY - 2);
			pGraphics.lineTo(pLeft, pEdgeY);
			pGraphics.endFill();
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
			_sections.push(tSection); // so holiday themes can recolor it

			tSection.addChild(pIcon);
			_sectionIcons.push(pIcon);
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

		// Added inside pTray under everything else, so it's above the tray but below holiday decorations (ex: its base sits in the snow cap)
		// pX/pY are in screen tray coordinates, like the rest of the layout
		private function _addTfmDecorationsButton(pX:Number, pY:Number, pTray:Sprite) : void {
			var tImage:Bitmap = new Resource.tfmDecorations(), tScale:Number = 0.75;
			var tImageHolder:Sprite = new Sprite();
			new DisplayWrapper(tImage).appendTo(tImageHolder).move(-(tImage.width*tScale*0.5+1), -(tImage.height*tScale)).toScale(tScale);

			var tDecorationsBtn:ButtonBase = new ButtonBase().move(pX - pTray.x, pY - pTray.y);
			pTray.addChildAt(tDecorationsBtn, 0);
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
