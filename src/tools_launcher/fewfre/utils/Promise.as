package tools_launcher.fewfre.utils
{
	/** Super basic promise; not cancelable, not chainable (can't return a value in then() to continue the chain with that value), etc */
	public class Promise {
		private var _deferred : Deferred = new Deferred();
		
		public function Promise(callback:Function) {
			callback(_deferred.resolve, _deferred.reject);
		}

		/** Note: Not chainable like normal Promises; cannot return a value the return another promise, ex: cannot do .then(res=>res.name).then() */
		public function then(onSuccess:Function):Promise {
			_deferred.then(onSuccess);
			return this;
		}

		public function catchError(onError:Function):Promise {
			_deferred.catchError(onError);
			return this;
		}

		public function finallyDo(onFinally:Function):Promise {
			_deferred.finallyDo(onFinally);
			return this;
		}
		
		////////////////////////////////
		// Static
		////////////////////////////////
		public static function resolve(value:*=undefined):Promise {
			var hasValue:Boolean = arguments.length > 0;
			return new Promise(function(resolve:Function, reject:Function):void {
				if(hasValue) resolve(value); else resolve();
			});
		}
		public static function reject(value:*=undefined):Promise {
			var hasValue:Boolean = arguments.length > 0;
			return new Promise(function(resolve:Function, reject:Function):void {
				if(hasValue) reject(value); else reject();
			});
		}
		
		public static function all(promises:Array):Promise {
			return new Promise(function(resolve:Function, reject:Function):void{
				var results:Array = new Array(promises.length);
				var remainingRef:Ref = new Ref(promises.length);
				var settledRef:Ref = new Ref(false);
				
				if (promises.length == 0) {
					settledRef.current = true;
					resolve(results);
					return;
				}
				
				for (var i:int = 0; i < promises.length; i++) {
					attach(promises[i] as Promise, i, results, remainingRef, resolve, reject, settledRef);
				}
			});
		}
		private static function attach(
			promise:Promise,
			index:int,
			results:Array,
			remainingRef:Ref,
			resolve:Function,
			reject:Function,
			settledRef:Ref
		):void {
			if (promise == null) {
				if (!settledRef.current) {
					settledRef.current = true;
					reject(new Error("all() expects only Promise values"));
				}
				return;
			}
			promise.then(function(value:*):void {
				results[index] = value;
				remainingRef.current--;
				if (remainingRef.current <= 0 && !settledRef.current) {
					settledRef.current = true;
					resolve(results);
				}
			});
			promise.catchError(function(error:*):void {
				if (settledRef.current) return;
				settledRef.current = true;
				reject(error);
			});
		}
	}
}

class Deferred {
	private var state:String = "pending";
	private var result:*;
	private var resultHasValue:Boolean;
	private var successCallbacks:Array = [];
	private var failureCallbacks:Array = [];
	private var finallyCallbacks:Array = [];

	public function resolve(value:*=undefined):void {
		if (state != "pending") return;
		resultHasValue = arguments.length > 0;

		state = "resolved";
		result = value;
		var callbacks:Array = successCallbacks.slice();
		_clearCallbacks();
		if(resultHasValue) _runCallbacks(callbacks, value); else _runCallbacks(callbacks);
		_runFinallyCallbacks();
	}

	public function reject(error:*=undefined):void {
		if (state != "pending") return;
		resultHasValue = arguments.length > 0;

		state = "rejected";
		result = error;
		var callbacks:Array = failureCallbacks.slice();
		_clearCallbacks();
		if(resultHasValue) _runCallbacks(callbacks, error); else _runCallbacks(callbacks);
		_runFinallyCallbacks();
	}

	public function then(onSuccess:Function):Deferred {
		if(onSuccess == null) return this;
		if (state == "resolved") {
			if(resultHasValue) onSuccess(result); else onSuccess();
		} else {
			if(state == "pending") successCallbacks.push(onSuccess);
		}
		return this;
	}

	public function catchError(onError:Function):Deferred {
		if(onError == null) return this;
		if (state == "rejected") {
			if(resultHasValue) onError(result); else onError();
		} else {
			if(state == "pending") failureCallbacks.push(onError);
		}
		return this;
	}
	
	private function _runCallbacks(callbacks:Array, value:*=undefined):void {
		var hasValue:Boolean = arguments.length > 1;
		for each (var callback:Function in callbacks) {
			// try {
				if(hasValue) callback(value); else callback();
			// } catch (error:Error) {
			// 	trace("Promise callback failed: " + error.message);
			// }
		}
	}

	private function _clearCallbacks():void {
		successCallbacks = [];
		failureCallbacks = [];
	}
	
	////////////////////////////////
	// Finally
	////////////////////////////////
	public function finallyDo(callback:Function):Deferred {
		if (callback == null) return this;
		if (state == "pending") {
			finallyCallbacks.push(callback);
		} else {
			_runFinallyCallback(callback);
		}
		return this;
	}
	private function _runFinallyCallbacks():void {
		var callbacks:Array = finallyCallbacks.slice();
		finallyCallbacks = [];

		for each (var callback:Function in callbacks) {
			_runFinallyCallback(callback);
		}
	}
	private function _runFinallyCallback(callback:Function):void {
		try {
			callback();
		} catch (error:Error) {
			trace("Promise final callback failed: " + error.message);
		}
	}
}

class Ref
{
	public var current:*;
	public function Ref(val:*) { current = val; }
}