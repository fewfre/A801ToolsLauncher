# Fewfre's A801 Tools Launcher
Allows opening other swf projects from a central location. This swf is designed to be loaded into an AIR app to allow downloaded usage.

## Building
Built with the [ActionScript & MXML](https://marketplace.visualstudio.com/items?itemName=bowlerhatllc.vscode-as3mxml) VS Code extension using `asconfig.json`. Set the AIR SDK in your own `.vscode/settings.json` (`as3mxml.sdk.framework`); it's gitignored since the path is machine-specific.

- Build: run the default build task, which outputs `tools.swf` in the project root.
- Debug: F5 runs "Build and Debug Tools Launcher SWF" in the Flash Player debug projector.
