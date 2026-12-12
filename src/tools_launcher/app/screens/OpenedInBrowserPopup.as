package tools_launcher.app.screens
{
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.MouseEvent;

	import tools_launcher.app.ui.GraphicHelpers;
	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;
	import tools_launcher.fewfre.utils.Fewf;
	
	public class OpenedInBrowserPopup extends Sprite
	{
		// Constants
		public static const CLOSE : String= "close_browser_popup";
		
		// Storage
		private var _tray : RoundRectangle;
		
		// Constructor
		// pData = {  }
		public function OpenedInBrowserPopup(pData:Object) {
			this.x = Fewf.stage.stageWidth * 0.5;
			this.y = Fewf.stage.stageHeight * 0.5;
			
			GraphicHelpers.createScreenBackdrop().appendTo(this).on(MouseEvent.CLICK, _onCloseClicked);
			
			// Background
			var tWidth:Number = 350, tHeight:Number = 100;
			_tray = new RoundRectangle(tWidth, tHeight).toOrigin(0.5).appendTo(this);
			_tray.drawAsTray();
			
			// Text
			new TextBase("", { size:18 }).setI18n("OpenedInBrowser").appendTo(_tray.root);
		}
		
		private function _onCloseClicked(pEvent:Event) : void {
			_close();
		}
		
		private function _close() : void {
			dispatchEvent(new Event(CLOSE));
		}
	}
}
