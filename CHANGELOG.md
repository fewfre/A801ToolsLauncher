## V1.2 - 18 December 2026
- An error message is now shown if a tool fails to load, instead of the loader staying up forever
- New holiday support: The icons now change for Transformice dressroom/shaman items on Valentines Day, Easter, Halloween, and Christmas seasons
	- Holidays now also theme the main screen: background/tray colors, ambient particles (hearts, petals, autumn leaves, snow), snow-capped/cobwebbed trays for Christmas/Halloween, and a greeting
- Tool load error message now has a "Retry" button, and the loading screen has a "Cancel" button
- Dead Maze dressroom can now also be set to open on app load (heart button)
- Version number now shown in the bottom right, which links to the source code
- Product button image is now brightened on hover instead of becoming more transparent
- [Code] Removed old AIR build stuff
- [Code] Switching swf build from FlashDevelop (as3proj) to VSCode's as3mxml extension (using asconfig.json)
- Added a new dev screen that can be opened with ` to visit links not on the main list (for testing purposes)
- [Code] Moved code into new `src/tools_launcher` to avoid needing to use src2/fewfre2 folder names
- [Code] Updated fewfre library to newer variants
- [Code] Lots of little cleanup
- [Code] `ParentApp` class and other `ext` folder stuff marked @deprecated in favor of:
	- `reopenSelectionLauncher`: now using a new `sharedEvents` listener on the child swf + passing the event name down to child swf via `reopenSelectionLauncherSharedEventName` on loader context parameters
	- `sharedData`: instead use global "SharedObject" with `launcherSessionId` (passed to tool via `loaderInfo.parameters`); was only used for "recent colors" before
	- `newFancySlider`: has already been unofficially deprecated for years with nothing using it, so no new replacement needed
	- With all of these no children need have their own awkward copies of this class anymore as it's entirely deprecated, although it will be left in this project for backwards compatibility, likely forever
- [Code] Improved error handling for loading logic & `reopenSelectionLauncher`
- [Code] Tools are now defined using a `Tool` enum
- [Code] Dev screen also shows the last uncaught error from a tool


## V1.1 - 4 January 2021
- Added more options
- Added text below options
- Sped up loading a bit


## V1.0 - 31 December 2020
- Basic launcher