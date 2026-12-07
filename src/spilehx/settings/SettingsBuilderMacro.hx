package spilehx.settings;

#if macro
import haxe.io.Path;
import haxe.macro.Context;
import haxe.macro.Expr;
import sys.FileSystem;
#end

class SettingsBuilderMacro {
	/** Generates typed groups referencing static members of direct package classes. */
	public static macro function fromPackage(pack:String):Array<Field> {
		final position = Context.currentPos();
		if (pack == null || !~/^[A-Za-z_][A-Za-z0-9_]*(\.[A-Za-z_][A-Za-z0-9_]*)*$/.match(pack))
			Context.error("Expected a non-empty Haxe settings package name", position);

		final fields = Context.getBuildFields();
		final existing:Map<String, Bool> = [for (field in fields) field.name => true];
		final visited:Map<String, Bool> = [];
		final relativeDirectory = pack.split(".").join("/");

		for (classPath in Context.getClassPath()) {
			final directory = Path.join([classPath, relativeDirectory]);
			if (!FileSystem.exists(directory) || !FileSystem.isDirectory(directory)) continue;
			final resolved = FileSystem.fullPath(directory);
			if (visited.exists(resolved)) continue;
			visited.set(resolved, true);
			final files = FileSystem.readDirectory(directory);
			files.sort(Reflect.compare);
			for (file in files) {
				if (!StringTools.endsWith(file, ".hx") || FileSystem.isDirectory(Path.join([directory, file]))) continue;
				final name = file.substr(0, file.length - 3);
				switch (Context.getType(pack + "." + name)) {
					case TInst(reference, _):
						if (existing.exists(name)) Context.error("Settings name clash: " + name, position);
						final objectFields:Array<ObjectField> = [];
						final typeFields:Array<Field> = [];
						for (member in reference.get().statics.get()) {
							typeFields.push({name: member.name, kind: FVar(Context.toComplexType(member.type)), pos: position});
							if (member.expr() == null) continue;
							final memberPath = pack.split(".").concat([name, member.name]);
							objectFields.push({field: member.name, expr: macro @:privateAccess $p{memberPath}});
						}
						existing.set(name, true);
						fields.push({
							name: name,
							access: [APublic, AStatic, AFinal],
							kind: FVar(TAnonymous(typeFields), {expr: EObjectDecl(objectFields), pos: position}),
							pos: position
						});
					default:
				}
			}
		}
		return fields;
	}
}
