package tools_launcher.fewfre.data
{
	public class SharedObjectKeyValueStore
	{
		private var _soManager : SharedObjectManager;
		private var _key : String;
		
		public function get key() : String { return _key; }
		
		public function SharedObjectKeyValueStore(som:SharedObjectManager, pKey:String):void {
			_soManager = som;
			_key = pKey;
		}
		public function get():* { return _soManager.getData(_key); }
		public function set(pVal:*):void { _soManager.setData(_key, pVal); }
		/** Only changes the value in memory, without saving it to disk (ex: to undo a set() whose save threw) */
		public function setWithoutSaving(pVal:*):void { _soManager.sharedObject.data[_key] = pVal; }
	}
}