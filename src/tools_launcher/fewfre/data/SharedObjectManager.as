package tools_launcher.fewfre.data
{
	import flash.net.SharedObject;

	public class SharedObjectManager {
		public var sharedObject:SharedObject;
		
		public function SharedObjectManager(storageID:String):void {
			sharedObject = SharedObject.getLocal(storageID);
		}
		public function getData(_key:String):* {
			return sharedObject.data[_key];
		}
		public function setData(_key:String,_val:*):void {
			sharedObject.data[_key] = _val;
			save();
		}
		public function save():void {
			// save the shared object
			sharedObject.flush();
		}
		
		/** Lets you bind a specific SharedObject and key together for convenience and to avoid any confusion on which SO the key belong to */
		public function makeStore(pKey:String) : SharedObjectKeyValueStore {
			return new SharedObjectKeyValueStore(this, pKey);
		}
	}
}