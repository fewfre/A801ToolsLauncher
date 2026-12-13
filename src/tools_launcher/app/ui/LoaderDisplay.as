package tools_launcher.app.ui
{
	import flash.display.Sprite;
	import flash.events.ProgressEvent;

	import tools_launcher.fewfre.display.RoundRectangle;
	import tools_launcher.fewfre.display.TextBase;
	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.utils.AssetManager;
	import tools_launcher.fewfre.utils.Fewf;

	public class LoaderDisplay
	{
		// Storage
		private var _root : Sprite;
		private var _loadingSpinner	: LoadingSpinner;
		private var _leftToLoadText	: TextBase;
		private var _loadProgressText: TextBase;
		
		// Constructor
		public function LoaderDisplay() {
			_root = new Sprite();
			new RoundRectangle(500, 200).toOrigin(0.5).drawAsTray().appendTo(_root);
			
			Fewf.assets.on(ProgressEvent.PROGRESS, _onLoadProgress).on(AssetManager.PACK_LOADED, _onPackLoaded);
			
			_loadingSpinner = new LoadingSpinner(2).move(0, -45).appendTo(_root);
			
			_leftToLoadText = new TextBase("", { size:18 }).move(0, 10).setI18n("loading", "⌛").appendTo(_root);
			_loadProgressText = new TextBase("", { size:18 }).move(0, 35).appendTo(_root);
		}
		public function move(pX:Number, pY:Number) : LoaderDisplay { _root.x = pX; _root.y = pY; return this; }
		public function appendTo(pParent:Sprite): LoaderDisplay { pParent.addChild(_root); return this; }
		public function removeSelf(): LoaderDisplay { if(_root.parent){ _root.parent.removeChild(_root); } return this; }
		
		public function destroy():void {
			Fewf.assets.off(ProgressEvent.PROGRESS, _onLoadProgress).off(AssetManager.PACK_LOADED, _onPackLoaded);
			_loadingSpinner.removeSelf().destroy();
			_leftToLoadText.dispose();
			_loadProgressText.dispose();
		}
		
		// For loads that don't go through Fewf.assets (ex: the tool swf download) - pass on their ProgressEvent values here
		public function setProgress(pBytesLoaded:Number, pBytesTotal:Number) : LoaderDisplay {
			_loadProgressText.setText(String(Math.floor(pBytesLoaded/1024))+" KB / "+String(Math.floor(pBytesTotal/1024))+" KB");
			return this;
		}

		public function setFinished() : LoaderDisplay {
			_leftToLoadText.setI18n("loading_finished");
			_loadProgressText.text = "";
			return this;
		}

		private function _onPackLoaded(e:FewfEvent) : void {
			_leftToLoadText.setI18n("loading", e.data.itemsLeftToLoad);
			if(e.data.itemsLeftToLoad <= 0) {
				setFinished();
			}
		}

		private function _onLoadProgress(e:ProgressEvent) : void {
			setProgress(e.bytesLoaded, e.bytesTotal);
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