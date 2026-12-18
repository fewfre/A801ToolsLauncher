package tools_launcher.app.ui
{
	import flash.display.Graphics;
	import flash.display.Shape;
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.utils.getTimer;

	import tools_launcher.app.data.HolidayTheme;

	// Ambient holiday particles (snow, hearts, etc); centered on its origin, and only animates while on the stage
	public class HolidayParticles extends Sprite
	{
		// Storage
		private var _width      : Number;
		private var _height     : Number;
		private var _particles  : Vector.<Particle> = new <Particle>[];
		private var _lastTime   : int;
		private var _elapsed    : Number = 0; // seconds; drives the sway/tumble waves

		// Constructor
		public function HolidayParticles(pWidth:Number, pHeight:Number) {
			_width = pWidth;
			_height = pHeight;
			// Purely decorative, so it should never block clicks on what's behind it
			mouseEnabled = false;
			mouseChildren = false;
			addEventListener(Event.ADDED_TO_STAGE, _onAddedToStage);
			addEventListener(Event.REMOVED_FROM_STAGE, _onRemovedFromStage);
		}
		public function appendTo(pParent:Sprite) : HolidayParticles { pParent.addChild(this); return this; }

		/////////////////////////////
		// Public
		/////////////////////////////
		/** Replaces the current particles with the ones for pTheme; null removes them all */
		public function setTheme(pTheme:HolidayTheme) : HolidayParticles {
			_clearParticles();
			if(pTheme) {
				var tCount:int = _getParticleCount(pTheme.particles);
				for(var i:int = 0; i < tCount; i++) {
					var tParticle:Particle = _newParticle(pTheme.particles);
					// Spread over the whole area at the start, so it doesn't look like they all just spawned at the edge
					tParticle.baseX = _randomRange(-_width*0.5, _width*0.5);
					tParticle.shape.y = _randomRange(-_height*0.5, _height*0.5);
					addChild(tParticle.shape);
					_particles.push(tParticle);
				}
			}
			_updateEnterFrame();
			return this;
		}

		public function dispose() : void {
			_clearParticles();
			removeEventListener(Event.ENTER_FRAME, _onEnterFrame);
			removeEventListener(Event.ADDED_TO_STAGE, _onAddedToStage);
			removeEventListener(Event.REMOVED_FROM_STAGE, _onRemovedFromStage);
		}

		/////////////////////////////
		// Animation
		/////////////////////////////
		private function _onAddedToStage(e:Event) : void { _updateEnterFrame(); }
		// `stage` is still set while REMOVED_FROM_STAGE is dispatched, so _updateEnterFrame() would leave it running; stop it directly
		private function _onRemovedFromStage(e:Event) : void { removeEventListener(Event.ENTER_FRAME, _onEnterFrame); }

		// Only run while visible and there's something to animate, so a loaded tool isn't slowed down by it
		private function _updateEnterFrame() : void {
			if(stage && _particles.length > 0) {
				if(!hasEventListener(Event.ENTER_FRAME)) {
					_lastTime = getTimer();
					addEventListener(Event.ENTER_FRAME, _onEnterFrame);
				}
			} else {
				removeEventListener(Event.ENTER_FRAME, _onEnterFrame);
			}
		}

		private function _onEnterFrame(e:Event) : void {
			var tNow:int = getTimer();
			// Time based so speed doesn't depend on the frame rate; capped so a long hitch doesn't teleport everything
			var tDelta:Number = Math.min((tNow - _lastTime) / 1000, 0.1);
			_lastTime = tNow;
			_elapsed += tDelta;

			var tTop:Number = -_height*0.5 - 15, tBottom:Number = _height*0.5 + 15;
			for each(var tParticle:Particle in _particles) {
				var tShape:Shape = tParticle.shape;
				tShape.y += tParticle.speedY * tDelta;
				tShape.x = tParticle.baseX + Math.sin(_elapsed * tParticle.swaySpeed + tParticle.phase) * tParticle.swayAmount;
				tShape.rotation += tParticle.spin * tDelta;
				if(tParticle.tumbles) {
					// Squashing it on one axis makes it look like it's flipping over as it falls
					tShape.scaleY = Math.cos(_elapsed * tParticle.swaySpeed * 1.7 + tParticle.phase);
				}

				// Wrap around to the opposite edge once it leaves the area
				if(tParticle.speedY > 0 && tShape.y > tBottom) { tShape.y = tTop; tParticle.baseX = _randomRange(-_width*0.5, _width*0.5); }
				else if(tParticle.speedY < 0 && tShape.y < tTop) { tShape.y = tBottom; tParticle.baseX = _randomRange(-_width*0.5, _width*0.5); }
			}
		}

		private function _clearParticles() : void {
			for each(var tParticle:Particle in _particles) { removeChild(tParticle.shape); }
			_particles.length = 0;
		}

		/////////////////////////////
		// Particle Types
		/////////////////////////////
		private function _getParticleCount(pType:String) : int {
			switch(pType) {
				case HolidayTheme.PARTICLES_SNOW: return 45;
				case HolidayTheme.PARTICLES_PETALS: return 22;
				case HolidayTheme.PARTICLES_LEAVES: return 16;
				case HolidayTheme.PARTICLES_HEARTS: return 16;
			}
			return 0;
		}

		private function _newParticle(pType:String) : Particle {
			var tParticle:Particle = new Particle();
			var tShape:Shape = tParticle.shape;
			var tGraphics:Graphics = tShape.graphics;
			tParticle.phase = Math.random() * Math.PI * 2;
			tParticle.swaySpeed = _randomRange(0.6, 1.4);

			switch(pType) {
				case HolidayTheme.PARTICLES_SNOW: {
					var tRadius:Number = _randomRange(1.2, 3.5);
					tGraphics.beginFill(0xFFFFFF);
					tGraphics.drawCircle(0, 0, tRadius);
					tGraphics.endFill();
					tShape.alpha = _randomRange(0.45, 0.9);
					tParticle.speedY = 8 + tRadius*9; // bigger flakes fall faster, which gives a bit of depth
					tParticle.swayAmount = _randomRange(6, 16);
					break;
				}
				case HolidayTheme.PARTICLES_HEARTS: {
					_drawHeart(tGraphics, _randomRange(5, 11), _randomItem([0xFF7FA8, 0xE8436E, 0xFFB3CB]));
					tShape.alpha = _randomRange(0.35, 0.7);
					tParticle.speedY = -_randomRange(10, 28); // float upward
					tParticle.swayAmount = _randomRange(8, 18);
					tShape.rotation = _randomRange(-15, 15);
					break;
				}
				case HolidayTheme.PARTICLES_PETALS: {
					var tPetalWidth:Number = _randomRange(4, 8);
					tGraphics.beginFill(_randomItem([0xF7C6D9, 0xC9E4A6, 0xFFF1A8, 0xBFD8F2, 0xD9C6F2]));
					tGraphics.drawEllipse(-tPetalWidth*0.5, -tPetalWidth*0.275, tPetalWidth, tPetalWidth*0.55);
					tGraphics.endFill();
					tShape.alpha = _randomRange(0.55, 0.9);
					tShape.rotation = Math.random() * 360;
					tParticle.speedY = _randomRange(10, 22);
					tParticle.swayAmount = _randomRange(12, 24);
					tParticle.spin = _randomRange(30, 90) * (Math.random() < 0.5 ? -1 : 1);
					break;
				}
				case HolidayTheme.PARTICLES_LEAVES: {
					_drawLeaf(tGraphics, _randomRange(5, 9), _randomItem([0xE07B2A, 0xC4501E, 0xD9A23A, 0xA8572A]));
					tShape.alpha = _randomRange(0.6, 0.9);
					tShape.rotation = Math.random() * 360;
					tParticle.speedY = _randomRange(14, 28);
					tParticle.swayAmount = _randomRange(14, 26);
					tParticle.spin = _randomRange(40, 120) * (Math.random() < 0.5 ? -1 : 1);
					tParticle.tumbles = true;
					break;
				}
			}
			return tParticle;
		}

		// Centered on 0,0; pSize is roughly the distance from the center to the edges
		private function _drawHeart(pGraphics:Graphics, pSize:Number, pColor:int) : void {
			pGraphics.beginFill(pColor);
			pGraphics.moveTo(0, pSize);
			pGraphics.curveTo(-pSize*1.2, pSize*0.1, -pSize*0.6, -pSize*0.5);
			pGraphics.curveTo(-pSize*0.2, -pSize*0.9, 0, -pSize*0.35);
			pGraphics.curveTo(pSize*0.2, -pSize*0.9, pSize*0.6, -pSize*0.5);
			pGraphics.curveTo(pSize*1.2, pSize*0.1, 0, pSize);
			pGraphics.endFill();
		}

		// Centered on 0,0; pSize is half the leaf's length
		private function _drawLeaf(pGraphics:Graphics, pSize:Number, pColor:int) : void {
			pGraphics.beginFill(pColor);
			pGraphics.moveTo(-pSize, 0);
			pGraphics.curveTo(0, -pSize*0.7, pSize, 0);
			pGraphics.curveTo(0, pSize*0.7, -pSize, 0);
			pGraphics.endFill();
			// Vein down the middle
			pGraphics.lineStyle(1, 0x000000, 0.25);
			pGraphics.moveTo(-pSize*0.8, 0);
			pGraphics.lineTo(pSize*0.8, 0);
		}

		/////////////////////////////
		// Helpers
		/////////////////////////////
		private function _randomRange(pMin:Number, pMax:Number) : Number { return pMin + Math.random() * (pMax - pMin); }
		private function _randomItem(pItems:Array) : * { return pItems[int(Math.random() * pItems.length)]; }
	}
}

import flash.display.Shape;

class Particle
{
	public var shape      : Shape = new Shape();
	public var baseX      : Number = 0; // x before sway is added
	public var speedY     : Number = 0; // px/s; negative moves up
	public var swayAmount : Number = 0; // px either side of baseX
	public var swaySpeed  : Number = 1; // radians/s
	public var phase      : Number = 0; // offset so particles don't all sway in sync
	public var spin       : Number = 0; // degrees/s
	public var tumbles    : Boolean = false;
}
