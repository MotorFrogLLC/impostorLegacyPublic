package funkin.utils;

import haxe.io.Bytes as HaxeBytes;

import lime.ui.FileDialog;
import lime.utils.Bytes;

import openfl.utils.ByteArray;
import openfl.net.FileFilter;
import openfl.filesystem.File;

typedef BrowseOptions =
{
	var ?typeFilter:Array<FileFilter>;
	var ?title:String;
	var ?defaultSearch:String;
}

/**
 * Utility class to make browsing and saving files a little bit more convenient
 */
@:nullSafety
class FileUtil
{
	public static function browseForFile(options:BrowseOptions, ?onSelect:String->Void, ?onCancel:Void->Void)
	{
		final title = options.title;
		final filters = options.typeFilter;
		final startPath = options.defaultSearch;
		
		FileDialog.openFile(FlxG.stage.window, title, (files, filter) -> {
			if (files != null && files.length > 0)
			{
				if (onSelect != null) onSelect(files[0]);
			}
			else
			{
				if (onCancel != null) onCancel();
			}
		}, @:privateAccess @:nullSafety(Off) File.__getFilterTypes(filters), startPath);
	}
	
	public static function browseForMultipleFiles(options:BrowseOptions, ?onSelect:Array<String>->Void, ?onCancel:Void->Void)
	{
		final title = options.title;
		final filters = options.typeFilter;
		final startPath = options.defaultSearch;
		
		FileDialog.openFile(FlxG.stage.window, title, (files, filter) -> {
			if (files != null && files.length > 0)
			{
				if (onSelect != null) onSelect(files);
			}
			else
			{
				if (onCancel != null) onCancel();
			}
		}, @:privateAccess @:nullSafety(Off) File.__getFilterTypes(filters), startPath, true);
	}
	
	public static function saveFile(data:Dynamic, ?fileName:String, ?onSelect:String->Void, ?onCancel:Void->Void)
	{
		if (data == null) return;
		
		var filters = null;
		if (fileName != null && fileName.extension().length > 0)
		{
			final ext:String = fileName.extension();
			filters = [new lime.ui.FileDialogFilter('*.$ext', ext)];
		}
		
		FileDialog.saveFile(FlxG.stage.window, 'Save', (file, filter) -> {
			if (file != null && file.length > 0)
			{
				Bytes.toFile(file, dynamicToBytes(data));
				
				if (onSelect != null) onSelect(file);
			}
			else
			{
				if (onCancel != null) onCancel();
			}
		}, filters, fileName);
	}
	
	public static function saveFileToPath(data:Dynamic, path:String, ensureDirectory:Bool = true):Bool
	{
		try
		{
			if (ensureDirectory && path.directory() != '' && !FunkinAssets.isDirectory(path.directory()))
			{
				FileSystem.createDirectory(path.directory());
			}
			
			Bytes.toFile(path, dynamicToBytes(data));
			return true;
		}
		catch (e)
		{
			Logger.log('Failed to save to $path\nException: $e', ERROR);
			return false;
		}
	}
	
	static function dynamicToBytes(input:Dynamic):Bytes
	{
		if (input is ByteArrayData || input is HaxeBytes) return input;
		
		final bytes = new ByteArray();
		bytes.writeUTFBytes(Std.string(input));
		
		return bytes;
	}
	
	/**
	 * Create a directory if it doesn't already exist.
	 * Only works on native.
	 *
	 * @param dir The path to the directory.
	*/
	public static function createDirIfNotExists(dir:String):Void
	{
		if (!FileSystem.exists(dir)) FileSystem.createDirectory(dir);
	}
	
	/**
	 * Runs platform-specific code to open a path in the file explorer.
	 *
	 * @param pathFolder The path of the folder to open.
	 * @param createIfNotExists If `true`, creates the folder if missing; otherwise, throws an error.
	 */
	public static function openFolder(pathFolder:String, createIfNotExists:Bool = true):Void
	{
		pathFolder = pathFolder.trim();
		
		if (createIfNotExists)
		{
			createDirIfNotExists(pathFolder);
		}
		else if (!FileSystem.exists(pathFolder))
		{
			throw 'Path is not a directory: "$pathFolder"';
		}
		
		#if windows
		Sys.command('explorer', [pathFolder.replace('/', '\\')]);
		#elseif mac
		Sys.command('open', [pathFolder]);
		#elseif linux
		var exitCode = Sys.command('xdg-open', [pathFolder]);
		if (exitCode == 0) return;
		var fileManagers:Array<String> = [
			'dolphin',
			'nautilus',
			'nemo',
			'thunar',
			'caja',
			'konqueror',
			'spacefm',
			'pcmanfm'
		];
		
		for (fm in fileManagers)
		{
			if (Sys.command('which', [fm]) == 0)
			{
				exitCode = Sys.command(fm, [pathFolder]);
				if (exitCode == 0) return;
			}
		}
		
		trace('No compatible file manager found for Linux.');
		#end
	}
}
