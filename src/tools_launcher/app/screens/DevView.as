package tools_launcher.app.screens
{
	import flash.display.*;
	import flash.events.*;

	import tools_launcher.app.data.ConstantsApp;
	import tools_launcher.app.data.Holidays;
	import tools_launcher.app.ui.GameButton;
	import tools_launcher.app.ui.GraphicHelpers;
	import tools_launcher.fewfre.display.ButtonBase;
	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;
	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.utils.Fewf;

	public class DevView extends Sprite
	{
		// Constants
		public static const CLOSE      : String = "close_dev_view";
		public static const URL_CHOSEN : String = "dev_view_url_chosen"; // FewfEvent, data = url path without protocol
		public static const HOLIDAY_CHANGED : String = "dev_view_holiday_changed"; // Holidays override was changed

		public static const DEV_VIEW_SWF_URLS: Array = [
			{ label:"TFM Dressroom (pre-showroom)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/dressroom/dressroom.swf" },
			{ label:"TFM Shaman Items (pre-showroom)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/shaman_items/app.swf" },
			{ label:"TFM Decorations (pre-showroom)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/decorations/app.swf" },
			// { label:"TFM Dressroom V1.34 (pre-showroom)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/dressroom/archive/V1.34-pre-showroom/dressroom.swf" },
			// { label:"TFM Shaman Items v1.15 (pre-showroom)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/shaman_items/archive/v1.15-pre-showroom/app.swf" },
			// { label:"TFM Decorations v1.5 (pre-showroom)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/decorations/archive/v1.5-pre-showroom/app.swf" },
			{ label:"TFM Dressroom V1.29h (pre 1px rounded rectangle size fix)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/dressroom/archive/V1.29h_pre_roundedrectangle_1px_bad_size_fix/dressroom.swf" },
			{ label:"TFM Showroom (test build)", url:ConstantsApp.A801_PROJECTS_URL+"transformice/showroom/archive/test/showroom.swf" },
		];

		// Holiday override choices; null = use the date
		private static const HOLIDAY_OVERRIDES: Array = [
			{ label:"Auto", value:null },
			{ label:"None", value:Holidays.NONE },
			{ label:"Valentine", value:Holidays.VALENTINE },
			{ label:"Easter", value:Holidays.EASTER },
			{ label:"Halloween", value:Holidays.HALLOWEEN },
			{ label:"Christmas", value:Holidays.CHRISTMAS }
		];

		// Storage
		private var _tray        : RoundRectangle;
		private var _holidayText : TextBase;
		private var _cacheBusterBtn : GameButton;
		private var _cacheBusterEnabled : Boolean = false;
		private var _errorText   : TextBase;
		private var _errorTextY  : Number; // Error text is last, and the tray grows to fit it

		// Constructor
		public function DevView() {
			this.x = Fewf.stage.stageWidth * 0.5;
			this.y = Fewf.stage.stageHeight * 0.5;

			/****************************
			* Click Tray
			*****************************/
			GraphicHelpers.createScreenBackdrop().appendTo(this).on(MouseEvent.CLICK, _onCloseClicked);

			/****************************
			* Background
			*****************************/
			// Origin is at the top, so the tray can be resized to fit the error text (see _layoutErrorText)
			var tBtnWidth:Number = 400, tBtnHeight:Number = 26, tBtnSpacing:Number = 6;
			_tray = new RoundRectangle(tBtnWidth + 40, 100).toOrigin(0.5, 0).appendTo(this);
			_tray.drawAsTray();

			var yy:Number = 22;
			TextBase.i18n("dev_view_title", { size:16, y:yy }).appendTo(_tray.root);
			yy += 25;

			/****************************
			* Url Buttons
			*****************************/
			for(var i:int = 0; i < DEV_VIEW_SWF_URLS.length; i++) {
				new GameButton(tBtnWidth, tBtnHeight).setTextUntranslated(DEV_VIEW_SWF_URLS[i].label).setOrigin(0.5, 0).setData(DEV_VIEW_SWF_URLS[i].url).move(0, yy).appendTo(_tray.root).on(ButtonBase.CLICK, _onUrlClicked);
				yy += tBtnHeight + tBtnSpacing;
			}

			/****************************
			* Holiday Override
			*****************************/
			yy += 4;
			_holidayText = new TextBase("", { size:12 }).move(0, yy + 8).appendTo(_tray.root);
			_updateHolidayText();
			yy += 20;

			var tHolidayBtnWidth:Number = (tBtnWidth - tBtnSpacing*(HOLIDAY_OVERRIDES.length-1)) / HOLIDAY_OVERRIDES.length;
			var xx:Number = -tBtnWidth*0.5;
			for(i = 0; i < HOLIDAY_OVERRIDES.length; i++) {
				new GameButton(tHolidayBtnWidth, tBtnHeight).setTextUntranslated(HOLIDAY_OVERRIDES[i].label).setOrigin(0, 0).setData(HOLIDAY_OVERRIDES[i].value).move(xx, yy).appendTo(_tray.root).on(ButtonBase.CLICK, _onHolidayClicked);
				xx += tHolidayBtnWidth + tBtnSpacing;
			}
			yy += tBtnHeight + tBtnSpacing;

			/****************************
			* Cache Buster
			*****************************/
			_cacheBusterBtn = new GameButton(tBtnWidth, tBtnHeight).setOrigin(0.5, 0).move(0, yy).appendTo(_tray.root).on(ButtonBase.CLICK, _onCacheBusterClicked) as GameButton;
			_updateCacheBusterText();
			yy += tBtnHeight + 10;

			/****************************
			* Last Tool Error
			*****************************/
			_errorTextY = yy;
			_errorText = new TextBase("", { size:10, color:0xAAAAAA }).enableWordWrapUsingWidth(tBtnWidth).appendTo(_tray.root);
			setLastToolError(null);
		}
		public function appendTo(pParent:Sprite) : DevView { _updateHolidayText(); pParent.addChild(this); return this; }
		public function removeSelf(): DevView { if(this.parent){ this.parent.removeChild(this); } return this; }
		public function on(type:String, listener:Function) : DevView { this.addEventListener(type, listener); return this; }
		public function off(type:String, listener:Function) : DevView { this.removeEventListener(type, listener); return this; }

		/** When on, every tool load gets a unique url, so a tool uploaded earlier today isn't served from the cache */
		public function get cacheBusterEnabled() : Boolean { return _cacheBusterEnabled; }

		/** pError is null if no tool has had an uncaught error this session */
		public function setLastToolError(pError:String) : DevView {
			// Stack traces can be long; cap both lines and length so the tray stays on screen
			var tMaxLines:int = 5, tMaxLength:int = 400;
			if(pError) {
				var tLines:Array = pError.split("\n");
				if(tLines.length > tMaxLines) { pError = tLines.slice(0, tMaxLines).join("\n") + "\n..."; }
				if(pError.length > tMaxLength) { pError = pError.substr(0, tMaxLength) + "..."; }
			}
			_errorText.setText("Last uncaught tool error: " + (pError || "none"));
			_layoutErrorText();
			return this;
		}

		private function _layoutErrorText() : void {
			var tHeight:Number = _errorTextY + _errorText.height + 15;
			_errorText.move(0, _errorTextY + _errorText.height*0.5);
			_tray.resize(_tray.width, tHeight);
			_tray.y = -tHeight*0.5; // Keep it centered
		}

		private function _onUrlClicked(pEvent:Event) : void {
			dispatchEvent(new FewfEvent(URL_CHOSEN, (pEvent.currentTarget as ButtonBase).data));
		}

		private function _onHolidayClicked(pEvent:Event) : void {
			Holidays.setOverride((pEvent.currentTarget as ButtonBase).data as String);
			_updateHolidayText();
			dispatchEvent(new Event(HOLIDAY_CHANGED));
		}

		private function _onCacheBusterClicked(pEvent:Event) : void {
			_cacheBusterEnabled = !_cacheBusterEnabled;
			_updateCacheBusterText();
		}

		private function _updateCacheBusterText() : void {
			_cacheBusterBtn.setTextUntranslated(_cacheBusterEnabled ? "Cache buster: On (tools always re-downloaded)" : "Cache buster: Off (tools re-downloaded once a day)");
		}

		private function _updateHolidayText() : void {
			var tOverride:String = Holidays.holidayOverride;
			var tCurrent:String = Holidays.getCurrentHoliday();
			_holidayText.setText("Holiday: " + (tOverride ? tCurrent + " (override)" : tCurrent + " (auto)"));
		}

		private function _onCloseClicked(pEvent:Event) : void {
			dispatchEvent(new Event(CLOSE));
		}
	}
}
