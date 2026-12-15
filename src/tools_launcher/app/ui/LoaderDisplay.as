package tools_launcher.app.ui
{
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.utils.clearTimeout;
	import flash.utils.setTimeout;

	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;

	public class LoaderDisplay
	{
		// Constants
		public static const CANCEL : String = "loader_display_cancel"; // Cancel button was clicked
		private static const CANCEL_BUTTON_DELAY_MS : int = 5000;
		
		// Storage
		private var _root              : Sprite;
		private var _loadingSpinner    : LoadingSpinner;
		private var _statusText        : TextBase;
		private var _loadProgressText  : TextBase;
		private var _cancelButton      : GameButton;
		private var _showCancelTimeout : uint;
		
		// Constructor
		public function LoaderDisplay() {
			_root = new Sprite();
			new RoundRectangle(500, 200).toOrigin(0.5).drawAsTray().appendTo(_root);
			
			_loadingSpinner = new LoadingSpinner(2).move(0, -45).appendTo(_root);
			
			_statusText = TextBase.i18n("loading", { size:18 }).move(0, 10).appendTo(_root);
			_loadProgressText = new TextBase("", { size:18 }).move(0, 35).appendTo(_root);
			
			// Lets the user back out of a slow / stuck load
			_cancelButton = new GameButton(100, 26).setText("cancel").setOrigin(0.5, 0).move(0, 60).appendTo(_root)
				.onButtonClick(function(e:Event):void{ _root.dispatchEvent(new Event(CANCEL)); }) as GameButton;
			// Only shown once the load has taken a while, so it doesn't flash up on quick loads
			_cancelButton.visible = false;
			_showCancelTimeout = setTimeout(function():void{ _cancelButton.visible = true; }, CANCEL_BUTTON_DELAY_MS);
		}
		public function move(pX:Number, pY:Number) : LoaderDisplay { _root.x = pX; _root.y = pY; return this; }
		public function appendTo(pParent:Sprite): LoaderDisplay { pParent.addChild(_root); return this; }
		public function removeSelf(): LoaderDisplay { if(_root.parent){ _root.parent.removeChild(_root); } return this; }
		public function on(pType:String, pListener:Function) : LoaderDisplay { _root.addEventListener(pType, pListener); return this; }
		public function off(pType:String, pListener:Function) : LoaderDisplay { _root.removeEventListener(pType, pListener); return this; }
		
		public function destroy():void {
			_loadingSpinner.removeSelf().destroy();
			_statusText.dispose();
			_loadProgressText.dispose();
			clearTimeout(_showCancelTimeout);
			_cancelButton.dispose();
		}
		
		// Pass on ProgressEvent values of the tool swf download here
		public function setProgress(pBytesLoaded:Number, pBytesTotal:Number) : LoaderDisplay {
			_loadProgressText.setText(String(Math.floor(pBytesLoaded/1024))+" KB / "+String(Math.floor(pBytesTotal/1024))+" KB");
			return this;
		}

		public function setFinished() : LoaderDisplay {
			_statusText.setI18n("loading_finished");
			_loadProgressText.text = "";
			return this;
		}
	}
}


import flash.display.Sprite;
import flash.events.Event;

import tools_launcher.fewfre.display.DisplayWrapper;

class LoadingSpinner extends Sprite
{
	// Storage
	private var _loadingSpinner	: Sprite;
	private var _speedScale	: Number = 1;
	
	// Constructor
	public function LoadingSpinner(pScale:Number=2) {
		_loadingSpinner = DisplayWrapper.wrap(new $Loader(), this).toScale(pScale).asSprite;
		
		addEventListener(Event.ENTER_FRAME, update);
	}
	public function move(pX:Number, pY:Number) : LoadingSpinner { x = pX; y = pY; return this; }
	public function appendTo(pParent:Sprite): LoadingSpinner { pParent.addChild(this); return this; }
	public function removeSelf(): LoadingSpinner { if(this.parent){ this.parent.removeChild(this); } return this; }
	public function setSpeedScale(pSpeedScale:Number): LoadingSpinner { _speedScale = pSpeedScale; return this; }
	
	public function destroy():void {
		removeEventListener(Event.ENTER_FRAME, update);
		_loadingSpinner = null;
	}
	
	public function update(pEvent:Event):void {
		var dt:Number = 0.1;
		if(_loadingSpinner != null) {
			_loadingSpinner.rotation += 360 * _speedScale * dt;
		}
	}
}