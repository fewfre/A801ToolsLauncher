package app2.ui
{
	import app2.data.*;
	import app2.ui.buttons.SpriteButton;

	import com.fewfre2.display.*;
	import com.fewfre2.events.*;
	import com.fewfre2.utils.*;

	import flash.display.*;
	import flash.events.*;

	public class DevView extends MovieClip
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
		private var _tray : RoundedRectangle;

		// Constructor
		public function DevView() {
			this.x = Fewf.stage.stageWidth * 0.5;
			this.y = Fewf.stage.stageHeight * 0.5;

			/****************************
			* Click Tray
			*****************************/
			var tClickTray:Sprite = addChild(new Sprite()) as Sprite;
			tClickTray.x = -5000;
			tClickTray.y = -5000;
			tClickTray.graphics.beginFill(0x000000, 0.35);
			tClickTray.graphics.drawRect(0, 0, -tClickTray.x*2, -tClickTray.y*2);
			tClickTray.graphics.endFill();
			tClickTray.addEventListener(MouseEvent.CLICK, _onCloseClicked);

			/****************************
			* Background
			*****************************/
			var tBtnWidth:Number = 600, tBtnHeight:Number = 26, tBtnSpacing:Number = 6;
			var tWidth:Number = tBtnWidth + 40, tHeight:Number = 60 + DEV_VIEW_SWF_URLS.length * (tBtnHeight + tBtnSpacing);
			_tray = addChild(new RoundedRectangle({ x:0, y:0, width:tWidth, height:tHeight, origin:0.5 })) as RoundedRectangle;
			_tray.drawSimpleGradient(ConstantsApp.COLOR_TRAY_GRADIENT, 15, ConstantsApp.COLOR_TRAY_B_1, ConstantsApp.COLOR_TRAY_B_2, ConstantsApp.COLOR_TRAY_B_3);

			var yy:Number = -tHeight*0.5 + 22;
			new TextBase({ text:"dev_view_title", size:16, y:yy }).appendTo(_tray);
			yy += 25;

			/****************************
			* Url Buttons
			*****************************/
			for(var i:int = 0; i < DEV_VIEW_SWF_URLS.length; i++) {
				var tBtn:SpriteButton = new SpriteButton({ text:"dev_view_url", width:tBtnWidth, height:tBtnHeight, originX:0.5, originY:0, data:DEV_VIEW_SWF_URLS[i] });
				tBtn.Text.setValues(DEV_VIEW_SWF_URLS[i]);
				tBtn.setXY(0, yy).appendTo(_tray).on(ButtonBase.CLICK, _onUrlClicked);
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
