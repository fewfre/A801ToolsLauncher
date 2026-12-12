package tools_launcher.fewfre.utils
{
	import flash.display.*;
	import flash.events.*;
	import flash.geom.*;

	
	public class FewfDisplayUtils
	{
		// Scale type: Contain
		public static function fitWithinBounds(pObj:DisplayObject, pMaxWidth:Number, pMaxHeight:Number, pMinWidth:Number=0, pMinHeight:Number=0) : DisplayObject {
			var tRect:Rectangle = pObj.getBounds(pObj);
			var tWidth:Number = tRect.width * pObj.scaleX;
			var tHeight:Number = tRect.height * pObj.scaleY;
			var tMultiX:Number = 1;
			var tMultiY:Number = 1;
			if(tWidth > pMaxWidth) {
				tMultiX = pMaxWidth / tWidth;
			}
			else if(tWidth < pMinWidth) {
				tMultiX = pMinWidth / tWidth;
			}
			
			if(tHeight > pMaxHeight) {
				tMultiY = pMaxHeight / tHeight;
			}
			else if(tHeight < pMinHeight) {
				tMultiY = pMinHeight / tHeight;
			}
			
			var tMulti:Number = 1;
			if(tMultiX > 0 && tMultiY > 0) {
				tMulti = Math.min(tMultiX, tMultiY);
			}
			else if(tMultiX < 0 && tMultiY < 0) {
				tMulti = Math.max(tMultiX, tMultiY);
			}
			else {
				tMulti = Math.min(tMultiX, tMultiY);
			}
			
			pObj.scaleX *= tMulti;
			pObj.scaleY *= tMulti;
			return pObj;
		}
		
		/**
		 * If an origin is set to null, it won't be touched
		 */
		public static function alignChildrenAroundAnchor(pSprite:Sprite, originX:Object=0.5, originY:Object=0.5, pDrawScaffolding:Boolean=false) : Sprite {
			var rect:Rectangle = pSprite.getBounds(pSprite);
			var offsetX:Number = originX != null ? -rect.width*(originX as Number) - rect.x : 0;
			var offsetY:Number = originY != null ? -rect.height*(originY as Number) - rect.y : 0;
			
			for(var i:int = 0; i < pSprite.numChildren; i++) {
				if(originX) pSprite.getChildAt(i).x += offsetX;
				if(originY) pSprite.getChildAt(i).y += offsetY;
			}
			
			if(pDrawScaffolding) {
				trace(rect.toString());
				pSprite.graphics.beginFill(0xFFFFFF);
				pSprite.graphics.lineStyle(1, 0xFFFFFF)
				pSprite.graphics.drawCircle(0, 0, 4);
				pSprite.graphics.moveTo(0, -32); pSprite.graphics.lineTo(0, 32);
				pSprite.graphics.moveTo(-32, 0); pSprite.graphics.lineTo(32, 0);
				pSprite.graphics.endFill();
			}
			
			return pSprite;
		}
		
		public static function handleErrorMessage(e:Error) : void {
			// var text:TextBase = new TextBase({ color:0xFF0000, x:Fewf.stage.stageWidth*0.25, y:Fewf.stage.stageHeight-25 });
			// text.setUntranslatedText("["+e.name+":"+e.errorID+"] "+e.message);
			// Fewf.stage.addChild(text);
			Fewf.dispatcher.dispatchEvent(new ErrorEvent(ErrorEvent.ERROR, false, false, "["+e.name+":"+e.errorID+"] "+e.message));
		}
		
		// because BitmapData's `drawWithQuality` function has had issues, this does the same thing
		public static function bitmapDataDrawBestQuality(pBitmap:BitmapData, source:IBitmapDrawable, matrix:Matrix=null) : BitmapData {
			// if(tBitmap.drawWithQuality) {
			// 	tBitmap.drawWithQuality(pObj, tMatrix, null, null, null, true, StageQuality.BEST);
			// } else {
				// trace(Fewf.stage.quality);
				var defaultQuality:* = Fewf.stage.quality;
				Fewf.stage.quality = StageQuality.BEST;
				pBitmap.draw(source, matrix, null, null, null, true);
				Fewf.stage.quality = defaultQuality;
			// }
			return pBitmap;
		}
	}
}
