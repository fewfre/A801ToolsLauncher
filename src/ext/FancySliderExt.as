package ext
{
	import fl.controls.Slider;
	import fl.events.*;

	import flash.events.*;
	
	/**
	 * @deprecated - original purpose was for ParentApp to pass this class to child apps who lost the styling of sliders in AIR apps,
	 * however this can instead be fixed by manually resetting the styles to the slider in the child app (ex: `_slider.setStyle('thumbUpSkin', SliderThumb_upSkin)`).
	 * Leaving this in for backwards compatibility only
	 */
	public class FancySliderExt extends Slider
	{
		// Storage
		public static const CHANGE : String = "fancy_change";
		
		// Constructor
		// pData = { x:Number, y:Number, value:int, max:int, width:Number }
		public function FancySliderExt(pData:Object)
		{
			super();
			
			try {
				this["componentInspectorSetting"] = true;
			}
			catch (e:Error) { };
			
			this.direction = "horizontal";
			this.enabled = true;
			this.liveDragging = false;
			this.minimum = 10;
			this.maximum = pData.max;
			this.snapInterval = 0;
			this.tickInterval = 0;
			this.value = pData.value;
			this.visible = true;
			
			try {
				this["componentInspectorSetting"] = false;
			}
			catch (e:Error) { };
			
			this.x = pData.x;
			this.y = pData.y;
			this.width = pData.width;
			
			this.addEventListener(fl.events.SliderEvent.CHANGE, _onChanged);
			this.addEventListener(fl.events.SliderEvent.THUMB_DRAG, _onChanged);
		}
		
		private function _onChanged(pEvent:Event) : void {
			dispatchEvent(new Event(FancySliderExt.CHANGE));
		}
		
		public function updateViaMouseWheelDelta(pDelta:*) : void {
			this.value += pDelta * 0.2;
		}
		
		public function getValueAsScale() : Number {
			return this.value * 0.1;
		}
	}
}
