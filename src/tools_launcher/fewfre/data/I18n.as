package tools_launcher.fewfre.data
{
	import flash.system.Capabilities;
	import flash.utils.Dictionary;

	import tools_launcher.fewfre.events.FewfEvent;
	import tools_launcher.fewfre.utils.Fewf;
	import tools_launcher.fewfre.utils.FewfUtils;
	import tools_launcher.fewfre.utils.Promise;
	
	public class I18n
	{
		// Constants
		public static function get GSO_LANG() : SharedObjectKeyValueStore { return Fewf.sharedObjectGlobal.makeStore('lang'); }
		
		// Storage
		private var _supportedLanguages    : Vector.<I18nLangData>;
		private var _configDefaultLangCode : String;
		private var _langLoadCacheBreak    : String;
		
		private var _messagesMap  : Dictionary;
		private var _defaultFont  : String = "Times New Roman";
		private var _lang         : String;
		
		// Properties
		public function get supportedLanguages() : Vector.<I18nLangData> { return _supportedLanguages; }
		public function get configDefaultLangCode() : String { return _configDefaultLangCode; }
		
		public function get defaultFont() : String { return _defaultFont; }
		public function get lang() : String { return _lang; }
		
		// Constants
		public static const FILE_UPDATED : String = "i18n_file_updated";
		
		// Constructor
		public function I18n() {
			_lang = "en";
			_messagesMap = new Dictionary();
			// Allows clearing of text by passing an empty string.
			_messagesMap[""] = { text:"" };
			// Loading text that's needed before translation text is retrieved.
			_messagesMap["loading"] = { text:"Items left to load: {0}" };
			_messagesMap["loading_finished"] = { text:"Loading complete. Initializing..." };
		}
		
		public function initConfigData(pLanguagesConfigObject:Object, pUrlCacheBreak:String) : void {
			_langLoadCacheBreak = pUrlCacheBreak;
			_configDefaultLangCode = pLanguagesConfigObject["default"];
			_supportedLanguages = new Vector.<I18nLangData>();
			for each(var tLangJson:Object in (pLanguagesConfigObject.list || [])) {
				_supportedLanguages.push(new I18nLangData(tLangJson));
			}
		}
		
		///////////////////////
		// Use active language
		///////////////////////
		public function setLangToLoadedLang(pLangCode:String) : void {
			// Parse the default first so any keys missing from the target language fall back to it.
			_parseFile(Fewf.assets.getData(_configDefaultLangCode));
			var tLangData:Object = Fewf.assets.getData(pLangCode);
			if(tLangData != null) {
				_lang = pLangCode;
				_parseFile(tLangData);
			} else {
				// The requested language could not be loaded; keep the default.
				_lang = _configDefaultLangCode;
				trace("[I18n](setLangToLoadedLang) Failed to load '" + pLangCode + "', using default language '" + _configDefaultLangCode + "'.");
			}
		}
		
		private function _parseFile(pJson:Object) : void {
			if(pJson == null) {
				trace("[I18n](_parseFile) No data to parse; skipping.");
				return;
			}
			_defaultFont = pJson.defaultFont;
			for(var key:String in pJson.strings) {
				/*_messagesMap[key] = new I18nData(pJson[key]);*/
				_messagesMap[key] = typeof pJson.strings[key] === "string" ? { text:pJson.strings[key] } : pJson.strings[key];
			}
			Fewf.dispatcher.dispatchEvent(new FewfEvent(FILE_UPDATED));
		}
		
		public function parseFile(pLang:String, pJson:Object) : void {
			_lang = pLang;
			_defaultFont = pJson.defaultFont;
			for(var key:String in pJson.strings) {
				/*_data[key] = new I18nData(pJson[key]);*/
				_messagesMap[key] = pJson.strings[key];
			}
			Fewf.dispatcher.dispatchEvent(new FewfEvent(FILE_UPDATED));
		}
		
		public function getData(pKey:String, pSilenceLog:Boolean=false) : Object {
			if(_messagesMap[pKey] != null) {
				return _messagesMap[pKey];
			} else {
				if(!pSilenceLog) trace("[I18n](getData) No key '"+pKey+"' exists.");
				return null;
			}
		}
		
		public function getResolvedData(pKey:String, pValues:Array=null, pSilenceLog:Boolean=false) : Object {
			var data:Object = getData(pKey, pSilenceLog);
			return {
				text: data == null ? "<"+pKey+">" : data.text != null ? FewfUtils.stringSubstitute(data.text, pValues || []) : "",
				scale: data && data.scale != null ? data.scale : 1,
				font: data && data.font != null ? data.font : Fewf.i18n.defaultFont
			};
		}
		
		public function getText(pKey:String, pSilenceLog:Boolean=false) : String {
			var data:* = getData(pKey, pSilenceLog);
			return data != null ? data.text : null;
		}
		
		///////////////////////
		// Loading Helpers
		///////////////////////
		private function _loadLanguages(pLangCodes:Array, pCallback:Function) : void {
			var tConfigDefaultLangCode:String = _configDefaultLangCode;
			if(!tConfigDefaultLangCode) throw new Error("Can't load languages until config file has loaded!");
			
			var tUrls:Array = pLangCodes
				.filter(function(pLangCode:String,i:*,a:*):Boolean{ return !Fewf.assets.getData(pLangCode) }) // Filter out any we've already loaded
				.map(function(pLangCode:String,i:*,a:*):String{ return Fewf.swfUrlBase+"resources/i18n/"+pLangCode+".json" });
			
			if(tUrls.length == 0) { pCallback(); return; }
			// Continue on load failure too, so the app falls back to whatever did load instead of stalling.
			Fewf.assets.loadArray(tUrls, { cb:_langLoadCacheBreak })
				.then(pCallback)
				.catchError(function(pError:*):void {
					trace("[I18n](_loadLanguages) Language load failed: " + pError);
					pCallback();
				});
		}
		
		/** @return Promise<never, never> */
		public function loadLanguagesIfNeededAndUseLastLang(pLangCodes:Array) : Promise {
			return new Promise(function(resolve:Function, reject:Function):void{
				_loadLanguages(pLangCodes, function():void {
					setLangToLoadedLang(pLangCodes[pLangCodes.length-1]);
					resolve();
				});
			});
		}
		
		///////////////////////
		// Languages List
		///////////////////////
		public function getConfigLangData(pLangCode:String=null) : I18nLangData {
			if(!pLangCode) { pLangCode = _lang; }
			for each(var langData:I18nLangData in _supportedLanguages) {
				if(langData.code == pLangCode) { return langData; }
			}
			return null;
		}
		
		/**
		 * Should only be called after `config` file loaded for best results
		 */
		public function getSystemDetectedDefaultLangCodeOrFallback() : String {
			// If user manually picked a language previously, override system check
			var detectedLang:* = I18n.GSO_LANG.get() || Capabilities.language;
			
			var tFlagDefaultLangExists:Boolean = false;
			// http://help.adobe.com/en_US/FlashPlatform/reference/actionscript/3/flash/system/Capabilities.html#language
			if(detectedLang) {
				// Capabilities.language returns a qualified locale like "en_US"; supported codes
				// may be short ("en") or hyphenated ("en-US"), so normalize both sides to base code.
				var tDetectedBase:String = detectedLang.split(/[-_]/)[0];
				for each(var langData:I18nLangData in _supportedLanguages) {
					if(detectedLang == langData.code || tDetectedBase == langData.code.split(/[-_]/)[0]) {
						return langData.code;
					}
					if(langData.code == _configDefaultLangCode) {
						tFlagDefaultLangExists = true;
					}
				}
			}
			// If no language found matching saved language or system language, default to either the app's default (english by default)
			return tFlagDefaultLangExists ? _configDefaultLangCode : "en";
		}
		
		/** Updates the `sharedObjectGlobal` used across fewfre apps with the specified language code */
		public function setGlobalSharedObjectLangCode(pLangCode:String) : void {
			I18n.GSO_LANG.set(pLangCode);
		}
	}
}