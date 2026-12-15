## V1.2 - 12 December 2026
- New holiday support: The icons now change for Transformice dressroom/shaman items on Valentines Day, Easter, Halloween, and Christmas seasons
- [Code] Removed old AIR build stuff
- [Code] Switching swf build from FlashDevelop (as3proj) to VSCode's as3mxml extension (using asconfig.json)
- Added a new dev screen that can be opened with ` to visit links not on the main list (for testing purposes)
- [Code] Moved code into new `src/tools_launcher` to avoid needing to use src2/fewfre2 folder names
- [Code] Updated fewfre library to newer variants
- [Code] Lots of little cleanup
- [Code] `ParentApp` class and other `ext` folder stuff marked @deprecated in favor of:
	- `reopenSelectionLauncher`: now using a new `sharedEvents` listener on the child swf + passing the event name down to child swf via `reopenSelectionLauncherSharedEventName` on loader context parameters
	- `sharedData`: instead using global "SharedObject"; since it was only used for "recent colors" and as part of this is was decided to remember it across sessions, it's unneeded; but if we do ever want session-only stuff, we can pass a sessionId (ex: timestamp upon opening) from this app and use that as a (temporary) global storage id
	- `newFancySlider`: has already been unofficially deprecated for years with nothing using it, so no new replacement needed
	- With all of these no children need have their own awkward copies of this class anymore as it's entirely deprecated, although it will be left in this project for backwards compatibility, likely forever
- [Code] Improved error handling for loading logic & `reopenSelectionLauncher`


## V1.1 - 4 January 2021
- Added more options
- Added text below options
- Sped up loading a bit


## V1.0 - 31 December 2020
- Basic launcher