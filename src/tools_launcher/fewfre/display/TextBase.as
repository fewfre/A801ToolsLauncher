package tools_launcher.fewfre.display
{
	import flash.display.Sprite;
	import flash.text.TextField;
	import flash.text.TextFieldAutoSize;
	import flash.text.TextFormat;
	import flash.text.TextFormatAlign;

	import tools_launcher.fewfre.utils.Fewf;

	public class TextBase extends Sprite
	{
		// Constants
		public static const DEFAULT_SIZE : Number = 12;
		public static const DEFAULT_COLOR : int = 0xC2C2DA;

		// Storage
		protected var _text       : String;
		protected var _field      : TextField;
		
		protected var _originX    : Number;
		protected var _originY    : Number;
		
		protected var _color      : int;
		protected var _size       : Number;
		protected var _font       : String;
		protected var _scale      : Number;
		protected var _align      : String;
		protected var _fitWidth   : Number = NaN;
		
		protected var _bold       : Boolean;
		protected var _italic     : Boolean;

		// Properties
		public function get text() : String { return _field.text; }
		public function set text(pVal:String) : void { setText(pVal); }
		
		public function get field() : TextField { return _field; }
		
		public function get color() : int { return _color; }
		public function set color(pVal:int) : void { _color = pVal; _render(); }
		public function get size() : Number { return _size; }
		public function set size(pVal:Number) : void { _size = pVal; _render(); }
		public function get font() : String { return _font; }
		public function set font(pVal:String) : void { _font = pVal; _render(); }
		public function get autoFitWidthEnabled() : Boolean { return !isNaN(_fitWidth); }

		// Constructor
		/**
		 * pArgs:
		 *   ?x:Number, ?y:Number, ?text:String,
		 *   ?origin:Number=0.5, ?originX:Number=0.5, ?originY:Number=0.5, ?alpha:Number=1,
		 *   ?font:String, ?size:Number, ?color:int,
		 */
		public function TextBase(pText:String, params:Object=null) {
			params = params || {};
			super();
			this.x = params.x != null ? params.x : 0;
			this.y = params.y != null ? params.y : 0;
			
			_color = params.color != null ? params.color : DEFAULT_COLOR;
			_size = params.size != null ? params.size : DEFAULT_SIZE;
			_font = params.font != null ? params.font : Fewf.i18n.defaultFont;
			_scale = 1;
			_align = params.align != null ? params.align : TextFormatAlign.CENTER;
			
			_bold = params.bold != null ? params.bold : false;
			_italic = params.italic != null ? params.italic : false;
			
			_text = pText;
			
			_originX = 0.5;
			_originY = 0.5;
			if(params.origin != null) { _originX = _originY = params.origin; }
			if(params.originX != null) { _originX = params.originX; }
			if(params.originY != null) { _originY = params.originY; }
			
			alpha = params.alpha != null ? params.alpha : 1;
			
			_field = addChild(new TextField()) as TextField;
			_render();
		}
		public function move(pX:Number, pY:Number) : TextBase { x = pX; y = pY; return this; }
		public function appendTo(pParent:Sprite): TextBase { pParent.addChild(this); return this; }
		public function setOrigin(pX:Number, pY:Object=null) : TextBase { _originX = pX; _originY = pY != null ? pY as Number : pX; _render(); return this; } // if no originY, then set both to originX value
		
		public function dispose() : void {
			if (!_field) return;
			if(_localizationBinding) { _localizationBinding.dispose(); _localizationBinding = null; }
			if (_field && _field.parent == this) removeChild(_field);
			_field = null;
		}
		
		/////////////////////////////
		// Render
		/////////////////////////////
		protected function _render() : void {
			if(!_field) return;
			if (autoFitWidthEnabled) { _scale = 1; }
			_field.defaultTextFormat = new TextFormat(_font, _size * _scale, _color, _bold, _italic, null, null, null, _align);
			_field.autoSize = TextFieldAutoSize.CENTER;
			_field.text = _getRenderText();
			
			// When auto fit width is enabled, we set scale to 1 above for every render, then detect if the text needs to be scaled down here
			if (autoFitWidthEnabled && _field.textWidth > 0) {
				_scale = Math.min(1, _fitWidth / (_field.textWidth + 4));
				if (_scale < 1) {
					_field.defaultTextFormat = new TextFormat(_font, _size * _scale, _color, _bold, _italic, null, null, null, _align);
					_field.text = _getRenderText();
				}
			}
			
			if(!_field.wordWrap) {
				_field.x = -_field.textWidth * _originX - 2;
			} else {
				// Since word wrapping uses a defined width, center on that instead
				_field.x = -_field.width * _originX - 2;
			}
			_field.y = -_field.textHeight * _originY - 2;
		}

		/////////////////////////////
		// Public
		/////////////////////////////
		public function setText(pText:String) : void {
			_disposeLocalizationBinding();
			_text = pText;
			_render();
		}
		
		public function enableWordWrapUsingWidth(pWidth:Number) : TextBase {
			_field.width = pWidth;
			_field.wordWrap = true;
			_render();
			return this;
		}
		
		/**
		 * Shrinks this text to fit within pWidth.
		 * When enabled, auto-fit determines the rendered scale and overrides any
		 * scale supplied by localization. The text will not be enlarged above its
		 * configured size.
		 */
		public function enableShrinkToAutoFitWidth(pWidth:Number) : TextBase {
			_fitWidth = pWidth > 0 ? pWidth : NaN;
			_field.wordWrap = false;
			_render();
			return this;
		}
		
		/////////////////////////////
		// Helper
		/////////////////////////////
		protected function _getRenderText() : String {
			return _text;
		}
		
		/////////////////////////////
		// Localization
		/////////////////////////////
		public static function i18n(pKey:String, params:Object=null) : TextBase { return new TextBase("", params).setI18n(pKey); }
		
		private var _localizationBinding : LocalizationBinding;
		public function get localizationBinding() : LocalizationBinding { return _localizationBinding; }
		
		public function setI18n(pKey:String, ...pValues) : TextBase {
			if(!_localizationBinding) _localizationBinding = new LocalizationBinding(this, pKey, pValues);
			else _localizationBinding.setLocalizedKey.apply(_localizationBinding, [pKey].concat(pValues)); // apply() used since only way to spread a rest parameter
			return this;
		}
		public function setI18nValues(...pValues) : TextBase { if(_localizationBinding) { _localizationBinding.setValues.apply(_localizationBinding, pValues) } return this; } // apply() used since only way to spread a rest parameter
		
		/** Internal helper for LocalizationBinding */
		public function $_applyLocalizedText(pText:String, pScale:Number, pFont:String):void { _text = pText; _font = pFont; _scale = pScale; _render(); }
		/** Internal helper for LocalizationBinding. */
		public function $_clearThisLocalizationBinding(binding:LocalizationBinding):void {
			if (_localizationBinding == binding) { _localizationBinding = null; }
		}
		
		private function _disposeLocalizationBinding():void {
			if(_localizationBinding) {
				_localizationBinding.dispose(false); _localizationBinding = null;
				_scale = 1;
			}
		}
	}
}

/////////////////////////////
//#region LocalizationBinding
/////////////////////////////
import tools_launcher.fewfre.data.I18n;
import tools_launcher.fewfre.display.TextBase;
import tools_launcher.fewfre.events.FewfEvent;
import tools_launcher.fewfre.utils.Fewf;

class LocalizationBinding
{
	// Storage
	private var _target:TextBase;
	private var _key:String;
	private var _values:Array;
	private var _disposed:Boolean = false;
	
	// Properties
	public function get key():String { return _key; }
	public function set key(value:String):void { _key = value; refresh(); }
	
	// Constructor
	public function LocalizationBinding(pTarget:TextBase, pKey:String, ...pValues) {
		_target = pTarget;
		_key = pKey;
		_values = _parseRestValues(pValues);

		Fewf.dispatcher.addEventListener(I18n.FILE_UPDATED, onFileUpdated);

		refresh();
	}

	public function dispose(pDetachFromTarget:Boolean=true):void {
		if (_disposed) { return; }

		_disposed = true;
		Fewf.dispatcher.removeEventListener(I18n.FILE_UPDATED, onFileUpdated);

		if(_target && pDetachFromTarget) _target.$_clearThisLocalizationBinding(this);
		_target = null;
		_values = null;
	}

	public function setLocalizedKey(pKey:String, ...pValues):void {
		_key = pKey;
		_values = _parseRestValues(pValues);
		refresh();
	}
	
	/** pValues should either be a a list of string-able values ( ex: setValues("foo", 2) ) or a single array with string-able values ( ex: setValues(["foo", 2]) ) */
	public function setValues(...pValues):void {
		_values = _parseRestValues(pValues);
		refresh();
	}

	public function refresh():void {
		if (_disposed || !_target) { return; }
		
		var data:Object = Fewf.i18n.getResolvedData(_key, _values);
		_target.$_applyLocalizedText(data.text, data.scale, data.font);
	}

	private function onFileUpdated(e:FewfEvent):void {
		refresh();
	}
	
	/** pValues should either be a a list of rest-ed string-able values ( ex: setValues("foo", 2) ) or a single array with string-able values ( ex: setValues( ["foo", 2] ) ) */
	private function _parseRestValues(pValues:Array) : Array {
		return pValues[0] is Array ? pValues[0].concat() : pValues;
	}
}