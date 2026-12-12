package tools_launcher.app.screens
{
	import flash.display.*;
	import flash.events.*;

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

		public static const DEV_VIEW_SWF_URLS: Array = [
			"projects.fewfre.com/a801/transformice/showroom/showroom.swf",
			"projects.fewfre.com/a801/transformice/dressroom/dressroom.swf",
			"projects.fewfre.com/a801/transformice/shaman_items/app.swf",
			"projects.fewfre.com/a801/transformice/decorations/app.swf"
		];

		// Storage
		private var _tray : RoundRectangle;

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
			var tBtnWidth:Number = 400, tBtnHeight:Number = 26, tBtnSpacing:Number = 6;
			var tWidth:Number = tBtnWidth + 40, tHeight:Number = 60 + DEV_VIEW_SWF_URLS.length * (tBtnHeight + tBtnSpacing);
			_tray = new RoundRectangle(tWidth, tHeight).toOrigin(0.5).appendTo(this);
			_tray.drawAsTray();

			var yy:Number = -tHeight*0.5 + 22;
			new TextBase("", { size:16, y:yy }).setI18n("dev_view_title").appendTo(_tray.root);
			yy += 25;

			/****************************
			* Url Buttons
			*****************************/
			for(var i:int = 0; i < DEV_VIEW_SWF_URLS.length; i++) {
				new GameButton(tBtnWidth, tBtnHeight).setTextUntranslated(DEV_VIEW_SWF_URLS[i].replace("projects.fewfre.com/a801/", "")).setOrigin(0.5, 0).setData(DEV_VIEW_SWF_URLS[i]).move(0, yy).appendTo(_tray.root).on(ButtonBase.CLICK, _onUrlClicked);
				yy += tBtnHeight + tBtnSpacing;
			}
		}
		public function appendTo(pParent:Sprite) : DevView { pParent.addChild(this); return this; }
		public function removeSelf(): DevView { if(this.parent){ this.parent.removeChild(this); } return this; }
		public function on(type:String, listener:Function) : DevView { this.addEventListener(type, listener); return this; }
		public function off(type:String, listener:Function) : DevView { this.removeEventListener(type, listener); return this; }

		private function _onUrlClicked(pEvent:Event) : void {
			dispatchEvent(new FewfEvent(URL_CHOSEN, (pEvent.currentTarget as ButtonBase).data));
		}

		private function _onCloseClicked(pEvent:Event) : void {
			dispatchEvent(new Event(CLOSE));
		}
	}
}
