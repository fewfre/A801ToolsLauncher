package tools_launcher.fewfre.utils
{
	import flash.display.MovieClip;
	import flash.events.ErrorEvent;
	import flash.events.Event;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	import flash.events.ProgressEvent;
	import flash.net.*;
	import flash.utils.Dictionary;
	import flash.utils.setTimeout;

	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.loaders.*;
	
	public class AssetManager
	{
		// Constants
		public static const LOADING_FINISHED:String = "asset_loading_finished";
		public static const PACK_LOADED:String = "asset_pack_loaded";
		
		// Storage
		private var _dispatcher : EventDispatcher;
		private var _applicationDomains:Array;
		private var _loadedData:Dictionary;
		
		// Constructor
		public function AssetManager() {
			super();
			_dispatcher = new EventDispatcher();
			_applicationDomains = [];
			_loadedData = new Dictionary();
		}
		public function on(type:String, listener:Function): AssetManager { _dispatcher.addEventListener(type, listener); return this; }
		public function off(type:String, listener:Function): AssetManager { _dispatcher.removeEventListener(type, listener); return this; }
		
		//////////////////////////////
		// Loading - Start
		//////////////////////////////
		/**
		 * Loads assets and returns a promise that resolves when loading is finished
		 * @param {string[]} pURLs Asset URLs to load
		 * @param {Object} [options] Optional loading options
		 * @param {string} [options.cb] Cache-breaker value to append to asset URLs
		 */
		public function loadArray(pURLs:Array, options:Object=null) : Promise {
			options = options || {};
			return _loadListInternal(pURLs, options.cb);
		}

		private function _loadListInternal(pURLs:Array, pCacheBreaker:String=null) : Promise {
			pURLs = pURLs.slice();
			var remainingRef:Ref = new Ref(pURLs.length);
			var i:int = -1, tItem:* = null;
			
			// Create promises for each asset and collect them
			var loadPromises:Array = [];
			while(pURLs.length > 0) { 
				i++;
				tItem = pURLs.shift();
				if(!(tItem is Array)) {
					loadPromises.push(_newLoader( tItem, pCacheBreaker, remainingRef ));
				} else {
					loadPromises.push(_newLoader( tItem[0], pCacheBreaker, remainingRef, tItem[1] ));
				}
			}
			
			// Wait for all to complete using Promise.all()
			return new Promise(function(resolve:Function, reject:Function):void {
				function fail(error:*):void {
					trace("[AssetManager](_loadListInternal) Loading failed: " + error);
					dispatchEvent(new ErrorEvent(ErrorEvent.ERROR, false, false, String(error)));
					reject(error);
				}

				Promise.all(loadPromises).then(function(results:Array):void {
					// All loading is done, now execute cleanup functions in order
					trace("[AssetManager](_loadListInternal) All resources loaded.");
					try {
						for (var i:int = 0; i < results.length; i++) {
							if (results[i] != null && results[i] is Function) {
								results[i]();
							}
						}
					} catch(err:Error) {
						// ex: JSON.parse failing on a malformed file
						fail(err.message);
						return;
					}
					trace("[AssetManager](_loadListInternal) All resources stored.");
					// Async to keep previous timing (callers ran a frame after storing)
					setTimeout(function():void{
						dispatchEvent(new Event(AssetManager.LOADING_FINISHED));
						resolve();
					}, 0);
				}).catchError(fail);
			});
		}
		
		private function _newLoader(pUrl:String, pCacheBreaker:String, pRemainingRef:Ref, pOptions:Object=null) : Promise {
			pOptions = pOptions || {};
			
			var tFileNameSplit:Array = pUrl.split("/").pop().split(".");
			var tName:String = pOptions.name || tFileNameSplit[0];
			var tType:String = pOptions.type || tFileNameSplit[1];
			
			if(pCacheBreaker && (Fewf.isExternallyLoaded || Fewf.isBrowserLoaded)) {
				pUrl += "?cb="+pCacheBreaker;
			}
			
			switch(tType) {
				case "swf":
				case "swc":
					return _newBinaryLoader(pUrl, pOptions.useCurrentDomain, pRemainingRef);
					break;
				case "txt":
				case "json":
					return _newTextLoader(pUrl, tName, tType, pRemainingRef);
					break;
				default:
					trace("[AssetManager](_newLoader) Unknown file type: "+tType);
					return Promise.resolve(null);
			}
		}
		
		//////////////////////////////
		// Loading - Binary
		//////////////////////////////
		private function _newBinaryLoader(pUrl:String, pUseCurrentDomain:Boolean, pRemainingRef:Ref) : Promise {
			return new Promise(function(resolve:Function, reject:Function):void{
				new AssetManagerBinaryLoader()
					.on(Event.COMPLETE, function(e:Event):void{ _onAssetsLoaded(e.target as AssetManagerBinaryLoader, resolve, pRemainingRef); })
					.on(IOErrorEvent.IO_ERROR, function(e:IOErrorEvent):void{ _onLoadError(e, reject); })
					.on(ProgressEvent.PROGRESS, _onCurrentUrlLoadingProgress)
					.load(pUrl, pUseCurrentDomain);
			});
		}
		
		private function _onAssetsLoaded(l:AssetManagerBinaryLoader, pResolve:Function, pRemainingRef:Ref) : void {
			// Resolve the promise with the cleanup callback so it can be executed later
			pResolve(function():void{
				_applicationDomains.push( l.applicationDomain );
				l.destroy();
			});
			_updateUrlLoadedCount(pRemainingRef);
		}
		private function _onLoadError(e:ErrorEvent, pReject:Function) : void {
			try {
				trace("[AssetManager](_onLoadError) ERROR("+e.errorID+"): Was not able to load url: "+e.target.url);
				Fewf.dispatcher.dispatchEvent(new ErrorEvent(ErrorEvent.ERROR, false, false, "["+e.type+":"+e.errorID+"] "+e.text));
			} catch(err:Error) {}
			
			pReject(e.text);
			// _updateUrlLoadedCount(); // count isn't needed here since AssetManagerBinaryLoader triggers COMPLETE even after errors, so having it here would make it trigger twice
		}
		
		//////////////////////////////
		// Loading - Text
		//////////////////////////////
		private function _newTextLoader(pUrl:String, pName:String, pType:String, pRemainingRef:Ref) : Promise {
			return new Promise(function(resolve:Function, reject:Function):void{
				var tUrlLoader:URLLoader = new URLLoader();

				function onComplete(e:Event):void { _onTextLoaded(e.target.data, e.target as URLLoader, pName, pType, resolve, cleanup, pRemainingRef); }
				function onError(e:IOErrorEvent):void { _onUrlLoadError(e, pUrl, reject, cleanup, pRemainingRef); }
				function cleanup():void {
					tUrlLoader.removeEventListener(Event.COMPLETE, onComplete);
					tUrlLoader.removeEventListener(IOErrorEvent.IO_ERROR, onError);
					tUrlLoader.removeEventListener(ProgressEvent.PROGRESS, _onCurrentUrlLoadingProgress);
				}
				tUrlLoader.addEventListener(Event.COMPLETE, onComplete);
				tUrlLoader.addEventListener(IOErrorEvent.IO_ERROR, onError);
				tUrlLoader.addEventListener(ProgressEvent.PROGRESS, _onCurrentUrlLoadingProgress);
				
				var tRequest2:URLRequest = new URLRequest(pUrl);
				// if(Fewf.isExternallyLoaded || Fewf.isBrowserLoaded) tRequest2.data = new URLVariables("cache=no+cache");
				tRequest2.requestHeaders.push(new URLRequestHeader("pragma", "no-cache"));
				tUrlLoader.load(tRequest2);
			});
		}
		
		private function _onTextLoaded(pTextData:*, pLoader:URLLoader, pKey:String, pType:String, pResolve:Function, cleanup:Function, pRemainingRef:Ref) : void {
			// Resolve the promise with the cleanup callback so it can be executed later
			pResolve(function():void{
				_loadedData[pKey] = pType === "json" ? JSON.parse(pTextData) : pTextData;
				cleanup();
			});
			_updateUrlLoadedCount(pRemainingRef);
		}
		private function _onUrlLoadError(e:IOErrorEvent, pUrl:String, pReject:Function, cleanup:Function, pRemainingRef:Ref) : void {
			try {
				trace("[AssetManager](_onUrlLoadError) ERROR("+e.errorID+"): Was not able to load url: "+pUrl);
				Fewf.dispatcher.dispatchEvent(new ErrorEvent(ErrorEvent.ERROR, false, false, "["+e.type+":"+e.errorID+"] "+e.text)); // NOTE: Sending the error here is new in Nov2026 rewrite; could be more spammy in some cases
				cleanup();
			} catch(err:Error) {}
			
			pReject(e.text);
			_updateUrlLoadedCount(pRemainingRef);
		}
		
		//////////////////////////////
		// Loading - End
		//////////////////////////////
		private function _onCurrentUrlLoadingProgress(e:ProgressEvent) : void {
			dispatchEvent(e);
			//trace("Loading: "+String(Math.floor(e.bytesLoaded/1024))+" KB of "+String(Math.floor(e.bytesTotal/1024))+" KB.");
		}
		
		private function _updateUrlLoadedCount(pRemainingRef:Ref) : void {
			pRemainingRef.current--;
			dispatchEvent(new FewfEvent(PACK_LOADED, { itemsLeftToLoad:pRemainingRef.current }));
		}
		
		private function dispatchEvent(e:Event):void {
			_dispatcher.dispatchEvent(e);
		}
		
		//////////////////////////////
		// Access Assets
		//////////////////////////////
		public function getData(pKey:String) : * {
			return _loadedData[pKey];
		}
		
		public function getLoadedClass(pName:String, pTrace:Boolean=false) : Class {
			for(var i:int = 0; i < _applicationDomains.length; i++) {
				if(_applicationDomains[i].hasDefinition(pName)) {
					return _applicationDomains[i].getDefinition( pName ) as Class;
				}
			}
			if(pTrace) { trace("[AssetManager](getLoadedClass) ERROR: No Linkage by name: "+pName); }
			return null;
		}
		public function getLoadedMovieClip(pName:String, pDontReturnNull:Boolean=false, pTrace:Boolean=false) : MovieClip {
			var tClass:Class = getLoadedClass(pName, pTrace);
			return tClass ? new tClass() : (pDontReturnNull ? new MovieClip() : null);
		}
	}
}

class Ref
{
	public var current:*;
	public function Ref(val:*) { current = val; }
}