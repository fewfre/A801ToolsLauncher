package tools_launcher.app.screens
{
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.MouseEvent;

	import tools_launcher.app.ui.GraphicHelpers;
	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;
	import tools_launcher.fewfre.utils.Fewf;

	public class MessagePopup extends Sprite
	{
		// Constants
		public static const CLOSE : String = "close_message_popup";

		private static const WIDTH         : Number = 350;
		private static const WIDTH_DETAILS : Number = 500;
		private static const HEIGHT        : Number = 100;

		// Storage
		private var _tray        : RoundRectangle;
		private var _messageText : TextBase;
		private var _detailsText : TextBase;

		// Constructor
		public function MessagePopup() {
			this.x = Fewf.stage.stageWidth * 0.5;
			this.y = Fewf.stage.stageHeight * 0.5;

			GraphicHelpers.createScreenBackdrop().appendTo(this).on(MouseEvent.CLICK, _onCloseClicked);

			// Background
			_tray = new RoundRectangle(WIDTH, HEIGHT).toOrigin(0.5).appendTo(this);
			_tray.drawAsTray();

			// Text
			_messageText = new TextBase("", { size:18 }).appendTo(_tray.root);
			_detailsText = new TextBase("", { size:11, color:0xAAAAAA }).enableWordWrapUsingWidth(WIDTH_DETAILS - 40).appendTo(_tray.root);
		}
		public function appendTo(pParent:Sprite) : MessagePopup { pParent.addChild(this); return this; }
		public function removeSelf(): MessagePopup { if(this.parent){ this.parent.removeChild(this); } return this; }
		public function on(pType:String, pListener:Function) : MessagePopup { this.addEventListener(pType, pListener); return this; }
		public function off(pType:String, pListener:Function) : MessagePopup { this.removeEventListener(pType, pListener); return this; }

		/////////////////////////////
		// Public
		/////////////////////////////
		/** pDetails is smaller untranslated text below the message (ex: error messages) */
		public function setMessage(pKey:String, pDetails:String=null) : MessagePopup {
			_messageText.setI18n(pKey);
			_detailsText.setText(pDetails || "");
			_detailsText.visible = !!pDetails;

			if(!pDetails) {
				_tray.resize(WIDTH, HEIGHT);
				_messageText.move(0, 0);
			} else {
				var tHeight:Number = 30 + _messageText.height + 10 + _detailsText.height + 20;
				_tray.resize(WIDTH_DETAILS, tHeight);
				var yy:Number = -tHeight*0.5 + 30;
				_messageText.move(0, yy + _messageText.height*0.5);
				yy += _messageText.height + 10;
				_detailsText.move(0, yy + _detailsText.height*0.5);
			}
			return this;
		}

		private function _onCloseClicked(e:Event) : void {
			removeSelf(); // Removes itself from stage automatically
			dispatchEvent(new Event(CLOSE));
		}
	}
}
