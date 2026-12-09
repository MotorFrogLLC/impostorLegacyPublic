package funkin.states.substates;

import funkin.Mods;
import funkin.data.CosmicubeData;
import funkin.input.TurboControl;
import funkin.game.shaders.RGBShader;

import flixel.group.FlxSpriteGroup;

class ModItem extends FlxSpriteGroup
{
	public var shiftUp:FunkinSprite;
	public var shiftDown:FunkinSprite;
	public var powerGlow:FunkinSprite;
	public var powerButton:FunkinSprite;
	public var optionsButton:FunkinSprite;
	public var buttons:Array<FunkinSprite>;
	
	public var card:FunkinSprite;
	public var icon:FunkinSprite;
	public var title:FlxText;
	
	public var id:String;
	public var meta:ModMeta;
	public var activated:Bool;
	public var selected:Bool = false;
	
	public var deselectShader:RGBPalette;
	
	public function new(x:Float = 0, y:Float = 0, id:String, meta:ModMeta)
	{
		super(x, y);
		
		deselectShader = new RGBPalette(0xff343030, 0xff203030, 0xff0a1010);
		deselectShader.mult = 0;
		
		this.id = id;
		this.meta = meta;
		card = new FunkinSprite(0, 0, Paths.image('menu/mods/card'));
		
		title = new FlxText(0, 25, 360, 'Mod title'); //#optical
		title.setFormat(Paths.font('AmaticSC-Bold.ttf'), 28, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, 0xa0101010);
		
		final iconPath:String = (id.length == 0 ? Paths.getPath('images/menu/mods/icon.png') : #if ASSET_REDIRECT Paths.trail + #end 'content/$id/icon.png');
		icon = new FunkinSprite(20, 0, FunkinAssets.exists(iconPath) ? FunkinAssets.getGraphic(iconPath, true) : Paths.image('menu/mods/defaultModIcon'));
		icon.setGraphicSize(115);
		icon.updateHitbox();
		
		icon.y = Math.round((card.height - icon.height) / 2);
		title.x = (icon.x + icon.width);
		
		add(card);
		add(icon);
		add(title);
		
		title.text = (meta?.name ?? id);
		title.borderSize = 1.25;
		
		shiftUp = new FunkinSprite(0, 0, Paths.image('menu/mods/shiftUp'));
		shiftDown = new FunkinSprite(0, 0, Paths.image('menu/mods/shiftDown'));
		powerButton = new FunkinSprite(0, 0, Paths.image('menu/mods/power'));
		optionsButton = new FunkinSprite(0, 0, Paths.image('menu/mods/options'));
		
		var xx:Float = 0;
		for (i => button in buttons = (id.length == 0 ? [optionsButton] : [powerButton, optionsButton, shiftUp, shiftDown]))
		{
			button.setPosition(xx, Math.round(card.height - button.height / 2 - 25 - 30));
			xx += (button.width + 2);
			if (button == optionsButton) xx += 15; //lol
			button.ID = i;
			add(button);
		}
		
		for (button in buttons) button.x += Math.round(icon.x + icon.width + (370 - xx) / 2);
		
		powerGlow = new FunkinSprite(powerButton.x - x, powerButton.y - y, Paths.image('menu/mods/powerGlow'));
		powerGlow.blend = HARDLIGHT;
		
		if (id.length > 0) add(powerGlow);
		
		icon.shader = card.shader = deselectShader.shader;
		
		activated = (id.length == 0 || Mods.enabled.contains(id));
		
		refresh();
	}
	
	var time:Float = 0;
	public override function update(elapsed:Float):Void
	{
		super.update(elapsed);
		
		if (powerGlow != null)
		{
			powerGlow.alpha = (Math.pow(powerButton.alpha, .6) + Math.sin(time * 450) * .05 * powerButton.alpha);
			time += elapsed;
		}
	}
	
	public function toggle():Void
	{
		activated = !activated;
		
		Mods.enabled.remove(id);
		Mods.disabled.remove(id);
		(activated ? Mods.enabled : Mods.disabled).push(id);
		
		refresh(true);
	}
	
	public function refresh(animate:Bool = false):Void
	{
		powerButton.color = (activated ? FlxColor.WHITE : 0xff604a4b);
		card.colorTransform.redOffset = card.colorTransform.greenOffset = card.colorTransform.blueOffset = (activated ? 0 : -30);
		
		if (animate)
		{
			if (activated)
			{
				// icon.colorTransform.redOffset = icon.colorTransform.greenOffset = icon.colorTransform.blueOffset = 32;
			}
		}
		
		FlxTween.cancelTweensOf(powerGlow.colorTransform);
		FlxTween.cancelTweensOf(icon.colorTransform);
		FlxTween.cancelTweensOf(deselectShader);
		FlxTween.cancelTweensOf(title);
		FlxTween.cancelTweensOf(card);
		FlxTween.cancelTweensOf(icon);
		
		var o:Float = (activated ? 0 : 16);
		
		if (animate)
		{
			FlxTween.color(title, .3, title.color, (activated ? FlxColor.WHITE : 0xffb08080), {ease: FlxEase.circOut});
			FlxTween.color(icon, .3, icon.color, (activated ? FlxColor.WHITE : 0xffb0b0b0), {ease: FlxEase.circOut});
			FlxTween.color(card, .3, card.color, (activated ? FlxColor.WHITE : 0xffffada0), {ease: FlxEase.circInOut});
			FlxTween.tween(icon.colorTransform, {redOffset: o, greenOffset: o, blueOffset: o}, .5, {ease: FlxEase.expoOut});
			FlxTween.tween(deselectShader, {mult: (activated ? 0 : .95)}, .3, {ease: FlxEase.expoOut});
			
			FlxTween.tween(powerGlow.colorTransform, {alphaOffset: (activated ? 0 : -255)}, .5, {ease: FlxEase.sineInOut});
		}
		else
		{
			title.color = (activated ? FlxColor.WHITE : 0xffb08080);
			icon.colorTransform.redOffset = icon.colorTransform.greenOffset = icon.colorTransform.blueOffset = o;
			powerGlow.colorTransform.alphaOffset = (activated ? 0 : -255);
			icon.color = (activated ? FlxColor.WHITE : 0xffb0b0b0);
			card.color = (activated ? FlxColor.WHITE : 0xffff8d90);
			deselectShader.mult = (activated ? 0 : .95);
		}
	}
}

class ModBox extends FlxSpriteGroup
{
	public var box:FunkinSprite;
	public var global:FunkinSprite;
	
	public var pet:funkin.objects.Pet;
	public var title:FlxText;
	public var desc:FlxText;
	
	public function new()
	{
		super();
		
		pet = new funkin.objects.Pet(0, 0, 'minicrewmate');
		
		box = new FunkinSprite(0, 0, Paths.image('menu/mods/box'));
		global = new FunkinSprite(0, 0, Paths.image('menu/mods/global'));
		global.setPosition(40, box.height - global.height - 40);
		
		title = new FlxText(0, -2, box.width, 'Mod title');
		title.setFormat(Paths.font('AmaticSC-Bold.ttf'), 50, FlxColor.WHITE, FlxTextAlign.CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		title.borderSize = 2;
		
		desc = new FlxText(35, 90, box.width - 70, 'Mod description');
		desc.setFormat(Paths.font('liber.ttf'), 22, 0xff333333, FlxTextAlign.JUSTIFY);
		
		add(box);
		add(desc);
		add(title);
		add(global);
		add(pet);
		
		updatePet('');
	}
	
	public function updatePet(petName:String):Void
	{
		pet.loadPet(petName);
		
		pet.scale.set(pet.scale.x * .55, pet.scale.y * .55);
		pet.updateHitbox();
		
		pet.x = (box.x + box.width - pet.width * .65 - 70);
		pet.y = (box.y + box.height - pet.height - 25);
	}
}

class ModsSubState extends funkin.backend.MusicBeatSubstate
{
	public static var vsImpostor:ModMeta = {
		name: 'VS IMPOSTOR: LEGACY',
		description: 'A from-the-ground-up remaster of the 2023 mod, VS IMPOSTOR V4. It intends to be faithful to the original experience, while introducing new tweaks and features to make it the definitive version of the mod you know and love!
A total-conversion mod for Friday Night Funkin\', in which you face off against colorful Among Us characters, in over 10 weeks and 57 songs!\n\nThis mod has plenty of content for you to explore, especially with brand-new awards and cosmetics for you to find and collect! And who knows? Maybe there are more secrets to discover...',
		global: true
	};
	
	public var modItems:FlxTypedSpriteGroup<ModItem> = new FlxTypedSpriteGroup();
	public var modBox:ModBox = new ModBox();
	public var folderButton:FunkinSprite;
	public var folderIcon:FunkinSprite;
	public var folderText:FlxText;
	public var backButton:FlxSprite;
	public var bg:flixel.system.FlxBGSprite;
	
	public var curSelect:Int = 0;
	public var curButton:Int = 0;
	
	var turboGroup:TurboControlGroup;
	var controlLEFT:TurboControl = TurboControl.fromControl('ui_left');
	var controlRIGHT:TurboControl = TurboControl.fromControl('ui_right');
	var controlDOWN:TurboControl = TurboControl.fromControl('ui_down');
	var controlUP:TurboControl = TurboControl.fromControl('ui_up');
	
	public var modCam:FlxCamera;
	public var lockMovement:Bool = false;
	
	public override function create()
	{
		super.create();
		
		modCam = FlxG.cameras.add(new FlxCamera(), false);
		modCam.bgColor = 0;
		modItems.cameras = [modCam];
		
		add(turboGroup = new TurboControlGroup());
		turboGroup.add(controlLEFT);
		turboGroup.add(controlRIGHT);
		turboGroup.add(controlDOWN);
		turboGroup.add(controlUP);
		
		add(bg = new flixel.system.FlxBGSprite());
		bg.alpha = 0;
		bg.color = FlxColor.BLACK;
		FlxTween.tween(bg, {alpha: .9}, .15, {ease: FlxEase.circOut});
		
		add(modItems);
		add(modBox);
		
		modBox.y = 50;
		modBox.x = (FlxG.width - modBox.width - 50);
		
		folderButton = new FunkinSprite().loadAtlas('menu/mods/folderButton');
		folderButton.addAnimByPrefix('normal', 'normal', 24, false);
		folderButton.addAnimByPrefix('hover', 'hover', 24, false);
		folderButton.playAnim('normal');
		folderButton.x = Math.round(modBox.x + Math.round(modBox.width - folderButton.width) / 2 - 40);
		folderButton.y = (FlxG.height - folderButton.height - 50);
		folderIcon = new FunkinSprite(0, 0, Paths.image('menu/mods/folderIcon'));
		folderIcon.spriteOffset.x = Math.round(folderButton.width / 2 - 20);
		folderIcon.setPosition(Math.round(folderButton.x + folderButton.width / 2), Math.round(folderButton.y + (folderButton.height - folderIcon.height) / 2));
		folderText = new FlxText(folderButton.x + 25, folderButton.y, folderButton.width - 50, 'Open content folder');
		folderText.setFormat(Paths.font('vcr.ttf'), 26, 0xff303030, FlxTextAlign.RIGHT);
		folderText.y = Math.round(folderText.y + (folderButton.height - folderText.height) / 2);
		
		add(folderButton);
		add(folderText);
		add(folderIcon);
		
		for (mod in Mods.all)
		{
			var meta:ModMeta = Mods.getPack(mod);
			
			Mods.currentModDirectory = mod;
			
			var item:ModItem = new ModItem(0, 0, mod, meta);
			item.ID = modItems.length;
			modItems.add(item);
		}
		modItems.add(new ModItem(0, 0, '', vsImpostor)).ID = (modItems.length - 1);
		
		Mods.currentModDirectory = null;
		
		backButton = new FlxSprite(0, 0, Paths.image('menu/common/menuBack'));
		backButton.setPosition(FlxG.width - backButton.width - 80, FlxG.height - backButton.height - 60);
		add(backButton);
		
		select(0);
		update(1);
		
		for (item in modItems.members)
		{
			var xx:Float = item.x;
			
			item.x = -item.width;
			item.alpha = .01;
		}
	}
	
	public override function update(elapsed:Float):Void
	{
		super.update(elapsed);
		
		if (!lockMovement && (controls.BACK || (backButton.alive && FlxG.mouse.justPressed && FlxG.mouse.overlaps(backButton))))
		{
			close();
			return;
		}
		
		final yOffset:Float = Math.round(modItems.length > 1 ? FlxMath.remapToRange(curSelect, 0, modItems.length - 1, 50, Math.min(50, -modItems.length * 156 + 6 + modCam.height - 50)) : 0);
		final lerp:Float = Math.exp(-elapsed * 20);
		
		var buttonSelected:Bool = false;
		
		if (FlxG.mouse.justMoved || FlxG.mouse.justPressed)
		{
			if (FlxG.mouse.overlaps(folderButton))
			{
				if (folderButton.getAnimName() != 'hover')
				{
					folderButton.playAnim('hover');
					FlxTween.cancelTweensOf(folderIcon.spriteOffset);
					FlxTween.tween(folderIcon.spriteOffset, {x: Math.round(folderButton.width / 2 - 20 + 15)}, .15, {ease: FlxEase.quadOut});
				}
				
				if (FlxG.mouse.justPressed)
				{
					for (obj in [folderIcon, folderButton, folderText])
					{
						obj.scale.set(.9, .9);
						FlxTween.tween(obj.scale, {x: 1, y: 1}, .5, {ease: FlxEase.expoOut});
					}
					
					FileUtil.openFolder(#if ASSET_REDIRECT Paths.trail + #end 'content');
				}
			}
			else if (folderButton.getAnimName() == 'hover')
			{
				folderButton.playAnim('normal');
				FlxTween.cancelTweensOf(folderIcon.spriteOffset);
				FlxTween.tween(folderIcon.spriteOffset, {x: Math.round(folderButton.width / 2 - 20)}, .15, {ease: FlxEase.quadOut});
			}
			
			for (item in modItems.members)
			{
				if (item.ID != curSelect || !FlxG.mouse.overlaps(item, modCam)) continue;
				
				for (button in item.buttons)
				{
					if (!FlxG.mouse.overlaps(button, modCam)) continue;
					
					buttonSelected = true;
					selectButton(button.ID - curButton);
					
					if (FlxG.mouse.justPressed) confirm();
					
					break;
				}
				
				if (buttonSelected) break;
			}
		}
		
		if (FlxG.mouse.justPressed && !buttonSelected)
		{
			for (item in modItems.members)
			{
				if (!FlxG.mouse.overlaps(item, modCam)) continue;
				
				select(item.ID - curSelect);
				
				break;
			}
		}
		
		for (item in modItems.members)
		{
			item.x = FlxMath.lerp(item.selected ? 0 : -24, item.x, lerp);
			item.y = FlxMath.lerp(yOffset + item.ID * 156, item.y, lerp);
			item.alpha = FlxMath.lerp(item.selected ? 1 : .5, item.alpha, Math.min(1, lerp));
			item.card.alpha = Math.pow(item.alpha, item.activated ? 3 : 1.25);
			
			for (button in item.buttons)
			{
				var alpha:Float = (item.selected ? (curButton % item.buttons.length) == button.ID ? 1 : .3 : item.alpha * .125);
				
				button.alpha = FlxMath.lerp(alpha, button.alpha, lerp);
			}
		}
		
		if (controls.BACK) close(); //todo tween
		
		if (controlUP.PRESSED || FlxG.mouse.wheel > 0) select(-1);
		if (controlDOWN.PRESSED || FlxG.mouse.wheel < 0) select(1);
		if (controlLEFT.PRESSED) selectButton(-1);
		if (controlRIGHT.PRESSED) selectButton(1);
		
		if (controls.ACCEPT) confirm();
	}
	
	@:access(funkin.data.CosmicubeData)
	public function select(mod:Int = 0):Void
	{
		modItems.members[curSelect].selected = false;
		curSelect = FlxMath.wrap(curSelect + mod, 0, modItems.length - 1);
		
		final curItem:ModItem = modItems.members[curSelect];
		curItem.selected = true;
		
		if (curItem.id != null && !Mods.enabled.contains(curItem.id)) Mods.enabled.push(curItem.id); // stupid hacky
		
		modBox.desc.alpha = (curItem.meta?.description != null ? 1 : .5);
		modBox.desc.size = (curItem.meta?.description != null ? 20 : 18);
		modBox.desc.text = (curItem.meta?.description ?? 'No description!');
		modBox.title.text = (curItem.meta?.name ?? curItem.id);
		modBox.global.visible = (curItem.meta?.global ?? false);
		
		if (mod != 0) FlxG.sound.play(Paths.sound('scrollMenu'), .6);
		
		var dir:String = (#if ASSET_REDIRECT Paths.trail + #end 'content/${curItem.id}/data/cosmicube');
		if (FunkinAssets.isDirectory(dir))
		{
			for (file in FunkinAssets.readDirectory(dir))
			{
				if (!file.endsWith('.json')) continue;
				
				var fileName:String = file.substr(0, file.indexOf('.json'));
				
				if (CosmicubeData.cosmicubeMetas.exists(fileName)) continue;
				
				var meta:CosmicubeMetadata = haxe.Json.parse(File.getContent('$dir/$file'));
				meta.fileName = fileName;
				meta.mod = curItem.id;
				
				CosmicubeData.cosmicubeList.push(fileName);
				CosmicubeData.cosmicubeMetas.set(fileName, meta);
				CosmicubeData.cosmicubeItems.set(fileName, CosmicubeData.getShopItems('$dir/$fileName/', meta));
			}
		}
		
		var pets:Array<String> = [];
		for (cosmicube => items in CosmicubeData.cosmicubeItems)
		{
			if ((CosmicubeData.cosmicubeMetas.get(cosmicube)?.mod ?? '') != curItem.id) continue;
			
			for (item in items)
			{
				if (item.type == 'pet') pets.push(item.fileName);
			}
		}
		
		modBox.updatePet(pets.length > 0 ? pets[FlxG.random.int(0, pets.length - 1)] : '');
		
		if (curItem.id != null && Mods.disabled.contains(curItem.id)) Mods.enabled.remove(curItem.id);
	}
	
	public function selectButton(mod:Int):Void
	{
		if (modItems.members[curSelect].buttons.length <= 1) return;
		
		if (mod != 0) FlxG.sound.play(Paths.sound('hover'), .6);
		
		curButton = FlxMath.wrap(curButton + mod, 0, modItems.members[curSelect].buttons.length - 1);
	}
	
	public function shiftMod(id:String, mod:Int = 0):Void
	{
		if (mod == 0) return;
		
		var pos:Int = Mods.all.indexOf(id);
		if (pos == -1) return;
		
		FlxG.sound.play(Paths.sound('select'), .6);
		
		Mods.all.remove(id);
		Mods.all.insert(FlxMath.wrap(pos + mod, 0, Mods.all.length), id);
		
		final curItem:ModItem = modItems.members[curSelect];
		
		var enabledMods:Array<String> = Mods.enabled.copy();
		Mods.enabled.resize(0);
		Mods.disabled.resize(0);
		
		var items:Array<ModItem> = [];
		while (modItems.members.length > 0) items.push(modItems.members.shift());
		for (item in items)
		{
			if (item.id.length == 0)
			{
				modItems.members.insert(item.ID = Mods.all.length, item);
				continue;
			}
			
			item.ID = Mods.all.indexOf(item.id);
			modItems.members.insert(item.ID, item);
			
			(enabledMods.contains(item.id) ? Mods.enabled : Mods.disabled).insert(item.ID, item.id);
		}
		
		curSelect = curItem.ID;
	}
	
	public function confirm():Void
	{
		final curItem:ModItem = modItems.members[curSelect];
		final button = curItem.buttons[curButton % curItem.buttons.length];
		
		switch (curButton)
		{
			case i if (button == curItem.powerButton):
				FlxG.sound.play(Paths.sound('cancelMenu'), .6);
				curItem.toggle();
				
			case i if (button == curItem.shiftUp):
				shiftMod(curItem.id, -1);
				
			case i if (button == curItem.shiftDown):
				shiftMod(curItem.id, 1);
				
			case i if (button == curItem.optionsButton):
				// trace('um');
		}
	}
	
	public override function beatHit():Void
	{
		super.beatHit();
		
		modBox.pet.onBeatHit(curBeat);
	}
	
	public override function destroy():Void
	{
		Mods.writeModList();
		
		FlxG.cameras.remove(modCam, true);
		super.destroy();
	}
}
