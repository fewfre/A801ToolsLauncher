package tools_launcher.app.ui
{
	import flash.display.DisplayObject;
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.geom.ColorTransform;

	public class ProductButton extends GameButton
	{
		// Constants
		private static const TEXT_COLOR      : int = 0xC2C2DA;
		private static const TEXT_COLOR_OVER : int = 0xE2E2FA;
		private static const IMAGE_COLOR      : ColorTransform = new ColorTransform();
		private static const IMAGE_COLOR_OVER : ColorTransform = new ColorTransform(1.25, 1.25, 1.25); // Image is brightened on hover

		// Storage
		private var _productImage : Sprite;
		private var _isMouseOver  : Boolean = false;

		// Constructor
		public function ProductButton(pWidth:Number, pHeight:Number) {
			super(pWidth, pHeight);
			// Roll out doesn't fire when removed while hovered (ex: tool button clicked), so reset the hover look for when it's shown again
			addEventListener(Event.REMOVED_FROM_STAGE, _onRemovedFromStage);
		}

		public function setVisuals(pLabel:String, pImage:DisplayObject, pImageScale:Number=1) : ProductButton {
			setProductImage(pImage, pImageScale);
			setText(pLabel);
			this.Text.y += _bg.height*0.5;
			return this;
		}

		// Can also be used later on to swap out the image (keeps its place in the display list and hover look)
		public function setProductImage(pImage:DisplayObject, pImageScale:Number=1) : ProductButton {
			var tNewImage:Sprite = new Sprite();
			tNewImage.addChild(pImage);
			pImage.x = -(pImage.width * pImageScale * 0.5 + 1);
			pImage.y = -(pImage.height * pImageScale * 0.5 + 1);
			pImage.scaleX = pImage.scaleY = pImageScale;

			if(_productImage && _productImage.parent) {
				tNewImage.transform.colorTransform = _productImage.transform.colorTransform;
				addChildAt(tNewImage, getChildIndex(_productImage));
				removeChild(_productImage);
			} else {
				addChild(tNewImage);
			}
			_productImage = tNewImage;
			return this;
		}

		/////////////////////////////
		// Render
		/////////////////////////////
		// Super handles the background; these handle the text/image hover look
		override protected function _renderUp() : void {
			// Also called on click, while the mouse is still over the button, so keep the hover look in that case
			if(_isMouseOver) { _renderOver(); return; }
			super._renderUp();
			_setHoverVisuals(false);
		}

		override protected function _renderDown() : void {
			super._renderDown();
			_setHoverVisuals(false);
		}

		override protected function _renderOver() : void {
			_isMouseOver = true;
			super._renderOver();
			_setHoverVisuals(true);
		}

		override protected function _renderOut() : void {
			_isMouseOver = false; // Set first, since super calls _renderUp()
			super._renderOut();
			_setHoverVisuals(false);
		}

		private function _onRemovedFromStage(e:Event) : void {
			_isMouseOver = false;
			_renderUp();
		}

		private function _setHoverVisuals(pOver:Boolean) : void {
			if(_text) _text.color = pOver ? TEXT_COLOR_OVER : TEXT_COLOR;
			if(_productImage) _productImage.transform.colorTransform = pOver ? IMAGE_COLOR_OVER : IMAGE_COLOR;
		}
	}
}
