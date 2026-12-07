# Validation status

The deleted library was reconstructed on 2026-12-07. This is a functional reconstruction, not a byte-for-byte recovery. Its former Git metadata and original validation log were not recovered.

`SETTINGS_LIB_PLAN.md` records historical successful isolated JavaScript generation, C++ typing/linking, scaffold preservation, custom source roots and expected-failure checks against the earlier implementation. Those results do **not** validate these reconstructed files; exact original tool versions and fixture artifacts are unavailable.

Current checks are static only: package metadata, macro entry points, historical implementation comparison, source-root/cache-refresh logic and whitespace. No compiler, builds, tests, generated applications, dependency registration or network operations were run during reconstruction. The local `spilehx-core` directory was absent during reconstruction, so its API contract was taken from earlier source inspection in this session.

When separately authorised, validate in a disposable consumer:

1. Initial compilation without settings source, followed by a repeated compile preserving existing file bytes.
2. Empty settings, typed groups, static methods, private fields, target conditionals and manually declared members.
3. Shared array/object identity and original initializer evaluation; assess members without typed expressions.
4. Custom source root, repeated class-path aliases, duplicate names and invalid/conflicting destinations.
5. JavaScript and full hxcpp compilation/linking; IDE completion and compiler-server behaviour separately.

Do not modify real consumer projects as part of isolated validation. Record actual commands, tool versions and outcomes before updating compatibility claims.
