package spilehx.settings;

#if macro
import haxe.io.Path;
import haxe.macro.Compiler;
import haxe.macro.Context;
import spilehx.core.macrotools.MacroTools;
import sys.FileSystem;
import sys.io.File;
#end

/** Initialization macro activated by extraParams.hxml. Never rewrites existing source. */
class SettingsSetupMacro {
	#if macro
	private static final SETTINGS_PACKAGE:String = "settings";
	private static final SETTINGS_FILE:String = "NewSettings.hx";
	private static final TEMPLATE:String = '@:build(spilehx.settings.SettingsBuilderMacro.fromPackage("settings"))\nclass NewSettings {}\n';

	public static function ensureProjectSettings():Void {
		final position = Context.currentPos();
		final sourceRoot = MacroTools.getSrcRoot();
		final absoluteRoot = Path.removeTrailingSlashes(Path.normalize(FileSystem.absolutePath(sourceRoot)));
		var configured = false;
		for (classPath in Context.getClassPath()) {
			if (Path.removeTrailingSlashes(Path.normalize(FileSystem.absolutePath(classPath))) == absoluteRoot) configured = true;
		}

		final settingsDirectory = Path.join([sourceRoot, SETTINGS_PACKAGE]);
		final settingsFile = Path.join([sourceRoot, SETTINGS_FILE]);
		try {
			if (FileSystem.exists(sourceRoot) && !FileSystem.isDirectory(sourceRoot)) throw "Source root is not a directory: " + sourceRoot;
			if (FileSystem.exists(settingsDirectory) && !FileSystem.isDirectory(settingsDirectory)) throw "Settings path is not a directory: " + settingsDirectory;
			if (FileSystem.exists(settingsFile) && FileSystem.isDirectory(settingsFile)) throw "Settings file path is a directory: " + settingsFile;

			MacroTools.ensureProjectFolder(settingsDirectory);
			// Core's helper can log creation failures without throwing.
			if (!FileSystem.exists(settingsDirectory) || !FileSystem.isDirectory(settingsDirectory)) throw "Unable to create settings directory: " + settingsDirectory;
			if (!FileSystem.exists(settingsFile)) {
				File.saveContent(settingsFile, TEMPLATE);
				// Refresh compiler directory caches after creating source during initialization.
				// Do not silently add a source root the consumer did not configure.
				if (configured) Compiler.addClassPath(sourceRoot);
			}
		} catch (error:Dynamic) {
			Context.error("Settings setup failed: " + Std.string(error), position);
		}
	}
	#end
}
