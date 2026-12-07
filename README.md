# spilehx-settings

Project-owned settings scaffolding and typed compile-time aggregation. Depends on `spilehx-core`; intended consumers are Haxe 4 JavaScript and hxcpp/C++ projects. Compiler and filesystem implementation stays in the macro context.

## Setup

Register/install the library and `spilehx-core`, then include it in each relevant target:

```hxml
-lib spilehx-settings
-cp src
```

Run compilation from the consumer project root. `extraParams.hxml` invokes `spilehx.settings.SettingsSetupMacro.ensureProjectSettings()` during compiler initialization, including compiler invocations used by tooling. This creates missing `src/settings/` and `src/NewSettings.hx`:

```haxe
@:build(spilehx.settings.SettingsBuilderMacro.fromPackage("settings"))
class NewSettings {}
```

Existing source is preserved without rewriting or automatic migration. Commit `NewSettings.hx` and settings classes as project source. Empty settings directories are valid and can be recreated when absent.

Source-root lookup and project-local path validation reuse core's `MacroTools`. The default is `./src`; an empty override also uses this default. A custom root requires both:

```hxml
-D IMPORT_FILE_PATH=./app-source
-cp app-source
```

The root must already be configured on the compiler class path. After creating `NewSettings.hx`, setup refreshes a matching configured class path to invalidate directory caches; it does not add an unconfigured root. File/directory conflicts and write failures abort compilation. Path validation is lexical project-local validation, not a symlink security sandbox.

## Settings classes

Place one matching primary class per `.hx` file directly in the scanned package:

```haxe
package settings;

class StorageSettings {
    #if !js
    public static final ROOT_FOLDER:String = "myapp";
    #end
}
```

Access it under the same target condition through `NewSettings.StorageSettings.ROOT_FOLDER`. Keep the class declared on both targets and guard target-specific imports/members. Helpers belong outside the scanned package. Manually declared members of `NewSettings` are preserved.

## Macro contract and value semantics

`SettingsBuilderMacro.fromPackage(pack:String):Array<Field>` is a build macro for `@:build`. Supply a non-null, non-empty Haxe package name resolvable through consumer class paths.

- Scans direct `.hx` files, visiting each resolved directory once. No recursive discovery.
- Resolves the type matching each filename and creates groups for classes; other type kinds are skipped. Secondary types are not independently scanned.
- Generates `public static final` groups with typed anonymous structures for autocomplete. Duplicate groups, including collisions with manual fields, produce `Settings name clash` errors. Module resolution and typing failures propagate.
- Typed static members are represented in the group type. Members with available typed expressions contribute references to original static fields, including private members through `@:privateAccess` and static methods with bodies. Members without expressions have no generated object value; initialized settings fields are the intended use.
- Values are captured during group initialization, not forwarded through getters. Reassigning an original static field does not update the group. Arrays/objects share identity; `final` does not provide deep immutability. Avoid cyclic static initialization.

There is no runtime configuration loader, recursive discovery, inheritance system or automatic environment override. Broadcast Manager's `REPO_VARS` embedding remains project-owned.

## Reconstruction and validation

Reconstructed on 2026-12-07 from `SETTINGS_LIB_PLAN.md`, the session's recorded contract and a historical consumer macro. See [VALIDATION.md](VALIDATION.md). This reconstruction has not been compiled or run. The core dependency version remains unpinned pending compatibility work; no publication or broad toolchain compatibility is claimed.

Generated consumer source is persistent, not disposable build output. No additional native commands are required by this library; C++ consumers still require their normal hxcpp toolchain.

## Licence

NON-AI-MIT; see [LICENSE](LICENSE).
