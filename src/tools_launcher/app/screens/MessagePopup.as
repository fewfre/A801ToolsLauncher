package tools_launcher.app.screens
{
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.MouseEvent;

	import tools_launcher.app.ui.GameButton;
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
		private static const BUTTON_WIDTH  : Number = 120;
		private static const BUTTON_HEIGHT : Number = 28;

		// Storage
		private var _tray        : RoundRectangle;
		private var _messageText : TextBase;
		private var _detailsText : TextBase;
		private var _button      : GameButton;
		private var _onButtonClick : Function;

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

			// Optional action button (ex: retry)
			_button = new GameButton(BUTTON_WIDTH, BUTTON_HEIGHT).setOrigin(0.5, 0).onButtonClick(_onButtonClicked).appendTo(_tray.root) as GameButton;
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
			_render();
			return this;
		}
		/**
		 * If pButtonKey is set, a button with that text is shown below the message; clicking it closes the popup and calls pOnButtonClick()
		 * (closing the popup any other way doesn't call it); call with no params to hide the button
		 */
		public function setButton(pButtonKey:String=null, pOnButtonClick:Function=null) : MessagePopup {
			_button.visible = !!pButtonKey;
			if(pButtonKey) { _button.setText(pButtonKey); }
			_onButtonClick = pOnButtonClick;
			_render();
			return this;
		}
		
		private function _render() : void {
			if(!_detailsText.visible && !_button.visible) {
				_tray.resize(WIDTH, HEIGHT);
				_messageText.move(0, 0);
			} else {
				var tHeight:Number = 30 + _messageText.height + (_detailsText.visible ? 10 + _detailsText.height : 0) + (_button.visible ? 15 + BUTTON_HEIGHT : 0) + 20;
				_tray.resize(_detailsText.visible ? WIDTH_DETAILS : WIDTH, tHeight);
				var yy:Number = -tHeight*0.5 + 30;
				_messageText.move(0, yy + _messageText.height*0.5);
				yy += _messageText.height;
				if(_detailsText.visible) {
					yy += 10;
					_detailsText.move(0, yy + _detailsText.height*0.5);
					yy += _detailsText.height;
				}
				if(_button.visible) {
					yy += 15;
					_button.move(0, yy);
				}
			}
		}

		private function _onButtonClicked(e:Event) : void {
			var tOnButtonClick:Function = _onButtonClick;
			_onButtonClick = null;
			removeSelf();
			if(tOnButtonClick != null) { tOnButtonClick(); }
		}

		private function _onCloseClicked(e:Event) : void {
			_onButtonClick = null; // Closed without clicking the button, so it shouldn't run later
			removeSelf(); // Removes itself from stage automatically
			dispatchEvent(new Event(CLOSE));
		}
	}
}
