package tools_launcher.app.ui
{
	import flash.display.DisplayObject;
	import flash.display.Sprite;

	public class ProductButton extends GameButton
	{
		// Constants
		private static const TEXT_COLOR       : int = 0xC2C2DA;
		private static const TEXT_COLOR_OVER  : int = 0xB2B2CA;
		private static const IMAGE_ALPHA_OVER : Number = 0.8;

		// Storage
		private var _productImage : Sprite;

		// Constructor
		public function ProductButton(pWidth:Number, pHeight:Number) {
			super(pWidth, pHeight);
		}

		public function setVisuals(pLabel:String, pImage:DisplayObject, pImageScale:Number=1) : ProductButton {
			setProductImage(pImage, pImageScale);
			setText(pLabel);
			this.Text.y += _bg.height*0.5;
			return this;
		}

		// Can also be used later on to swap out the image (keeps its place in the display list and hover alpha)
		public function setProductImage(pImage:DisplayObject, pImageScale:Number=1) : ProductButton {
			var tNewImage:Sprite = new Sprite();
			tNewImage.addChild(pImage);
			pImage.x = -(pImage.width * pImageScale * 0.5 + 1);
			pImage.y = -(pImage.height * pImageScale * 0.5 + 1);
			pImage.scaleX = pImage.scaleY = pImageScale;

			if(_productImage && _productImage.parent) {
				tNewImage.alpha = _productImage.alpha;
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
		// Super handles the background; these just restore the original text/image hover look
		override protected function _renderDown() : void {
			super._renderDown();
			_setHoverVisuals(false);
		}

		override protected function _renderOver() : void {
			super._renderOver();
			_setHoverVisuals(true);
		}

		override protected function _renderOut() : void {
			super._renderOut();
			_setHoverVisuals(false);
		}

		private function _setHoverVisuals(pOver:Boolean) : void {
			if(_text) _text.color = pOver ? TEXT_COLOR_OVER : TEXT_COLOR;
			if(_productImage) _productImage.alpha = pOver ? IMAGE_ALPHA_OVER : 1;
		}
	}
}
