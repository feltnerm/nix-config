# Den migration plan

Replace the configuration builders in `flake/feltnerm/` with Den. Keep flake-parts for packages, overlays, dev shells, formatting, and topology. The first milestone changes **how configurations are assembled**, not the features in `modules/` or the layout of `configs/`.

## 1. Establish the compatibility baseline

- Keep the existing NixOS output names: `codemonkey`, `markbook`, and `virtmark`. `codemonkey` and `markbook` have an integrated Home Manager profile for `mark`; `virtmark` has no declared Den user or HM profile, and its cloud-init/SSH behavior must not change. The files under `configs/nixos/virtmark/{user,home}/` are not currently loaded just because they exist.
- Keep standalone `mark` on both `x86_64-linux` and `aarch64-darwin`, along with the current state versions, home paths, and theme behavior. The integrated themes are mocha on `codemonkey` and latte on `markbook`; standalone defaults to mocha. Keep OS/HM package policy, HM backup and package settings, and the existing OS module dependencies.
- Keep `homeModules.default`, `darwinModules.default`, and `overlays.default` as ordinary outputs the external flake can use **without adopting Den**. Keep `nixosModules.default` and `nixosModules.vm-base` for the checked-in example and existing users. Confirm the actual consumer's import lists and arguments before changing what these exports include; the checked-in example only exercises NixOS and the overlay.
- Plan to retire the old builder API (`feltnerm.nixos.hosts`, `feltnerm.nixos.vms`, `feltnerm.darwin.hosts`, `feltnerm.home.users`, and its export as `flakeModules.default`) once the consumer audit confirms it is unused. Do not conflate that API with the `feltnerm.*` options inside the exported system and HM modules.

Baseline spot checks on the current branch: both physical NixOS hosts evaluated to their top-level derivations, both `virtmark` VM targets evaluated to derivations, the Linux standalone home evaluated to its activation derivation, and the example consumer evaluated to its system derivation. The current macOS `mark` profile can trigger a Darwin build during evaluation (Stylix/Nixvim); validate the real profile on macOS rather than treating a Linux platform-mismatch error as a Den regression. No systems were built or switched for this plan.

## 2. Wire Den into flake-parts and declare the inventory

1. Add a locked Den input and import `inputs.den.flakeModule` in a small `flake/den/` subtree. Start the spike with the supplied Den revision (`77802391d488bf01bf36b1710ac7f62fc180e476`); lock a fetchable upstream revision before merging, not a path under `_den-refactor-plan/`. Verify pure evaluation in CI: this revision falls back to an evaluation-time `gen` fetch unless `inputs.gen` is supplied. If needed, pin the `gen` hub from Den's CI lock as an explicit flake input. Avoid unrelated input updates.
2. Declare `den.hosts` and `den.homes` in `flake/den/inventory.nix` (or equivalent). Retain the explicit two-system matrix in `den.systems`; in the supplied revision Den uses it for both entity traversal and flake-parts `systems`. Keep the current `darwin` input name: that is what Den's Darwin builder expects. Keep Home Manager's existing flake-parts module for its `homeModules` and `homeConfigurations` options; check for duplicate option declarations before adding any output schema.
3. Use Den's instance `includes` for local modules or inline config, and `den.aspects` for reusable named configuration. Class modules are ordinary Nix modules: `imports`, `options`, `config`, and `lib.mkDefault`/`lib.mkForce` still work. Use `den.schema.{host,user,home}` for typed fields that aspects read, not to mirror all NixOS or HM options. No new host or home is created by a directory scan.

Example inventory shape (illustrative, not implementation):

```nix
{ den, lib, ... }:
{
  den.hosts.x86_64-linux = {
    codemonkey.users.mark = {
      classes = [ "homeManager" ];
      includes = [
        { homeManager.feltnerm.theme = lib.mkForce "catppuccin-mocha"; }
      ];
    };
    markbook.users.mark = {
      classes = [ "homeManager" ];
      includes = [
        { homeManager.feltnerm.theme = lib.mkForce "catppuccin-latte"; }
      ];
    };
    virtmark.includes = [ den.aspects.vm-base ];
  };
  den.homes.x86_64-linux.mark = { };
  den.homes.aarch64-darwin.mark = { };
}
```

A host can add `includes = [ { nixos.imports = [ ./local-module.nix ]; } ];`, a host user can use `user` for account-fragment options or `homeManager` for HM options, and a standalone home can include `homeManager` modules on its own declaration. Use `users` on each host for membership; use `den.users` only if there are shared user fields worth defining once. `virtmark` is a NixOS host with a VM aspect, not a separate registry or builder. Give the VM base one attachment point rather than importing it both from the VM aspect and `configs/nixos/virtmark/default.nix`.

## 3. Bridge the existing layout and defaults

Implement one small path resolver and attach it through `den.schema.host.includes`, `den.schema.user.includes`, and `den.schema.home.includes`. It returns ordinary module imports in the correct Den class. Keep `feltnerm.conventions` as local flake-parts options initially, defaulting `configsPath` to the repository's `configs/` directory (`../../configs` from `flake/den/conventions.nix`). These options do not declare or build entities.

| Scope | Default path, then fallback | Destination |
| --- | --- | --- |
| Host | `configs/<class>/<host>/default.nix`, then `configs/<class>/<host>/<host>.nix` | `nixos` or `darwin` |
| OS config for a host user | `configs/<class>/<host>/user/<user>/default.nix`, then `configs/<class>/<host>/user/<user>.nix` | Enclosing OS configuration |
| Integrated home | Shared `configs/home/<user>/default.nix` (fallback `<user>/<user>.nix` under `configs/home/`), plus `configs/<class>/<host>/home/<user>/default.nix` (fallback `configs/<class>/<host>/home/<user>.nix`) | That user's `homeManager` class |
| Standalone home | Shared home path above, keyed by `home.userName` | That standalone home's `homeManager` class |

- Check the actual `default.nix` file, not merely the directory, so the fallback works. Use the declared host key (`host.name`) for paths even when `networking.hostName` differs. Keep the directory-name overrides; report missing files with the entity and both attempted paths. Keep required-file behavior for applicable layers on existing hosts and add an explicit per-layer opt-out for declarations configured entirely with aspects or inline modules. Do not look for HM files for users without the `homeManager` class. A standalone `user@host` home still gets just the shared conventional home file unless it opts into additional config; it must not inherit the legacy integrated profile accidentally.
- Existing `user/*.nix` files are **full OS modules** (they already set `users.users.<name>`), not `user`-class account fragments. Attach them to the user's `nixos`/`darwin` class and explicitly enable `den.batteries.user-aspects` on the hosts that accept those contributions. Do not rely on Den's temporary implicit user-to-host behavior. Let Den's HM integration select the OS module and route HM class content; attach host-side HM settings only where HM is active (the pin has `den.schema.hm-host.includes`). The empty HM integration on the old userless VM can disappear.
- Wrap the existing base modules and external dependencies in class-specific aspects: shared system settings plus the appropriate NixOS/Darwin modules; shared HM defaults for both home modes; standalone-only agenix as today. Keep current hostname and account defaults overrideable. Den's `hostname` and `define-user` batteries are useful references but set ordinary-priority values; use them only where the behavior matches. A small default aspect can preserve `mkDefault` priority and NixOS-specific `isNormalUser`, `createHome`, and group settings. Do not send Linux-only account fields to nix-darwin. Keep state versions in their current modules.
- Preserve import-time args used by unchanged modules. `configs/nixos/{codemonkey,markbook}/default.nix` and `configs/home/mark/default.nix` read `inputs` inside `imports`; `_module.args` alone cannot satisfy that. Use the HM host's `extraSpecialArgs` for integrated HM and a thin Den `instantiate` hook for legacy host or standalone modules that need real `specialArgs`/`extraSpecialArgs`. Such a hook accepts Den's module list (and `pkgs` for standalone HM) and delegates; it does not enumerate entities, construct users, or publish outputs. Preserve `feltnermTheme` in migrated homes so the external module's fallback and local overrides still behave as before. Check the existing `hostname`/`username`/`system` argument surface and preserve it in the relevant contexts during cutover; keep Den's `osConfig` behavior if extending the standalone hook to declared `user@host` homes. New aspects should normally close over flake inputs instead of adding more global args.

Den's `import-tree` battery is not a drop-in for this layout: it imports class subdirectories such as `_nixos` and `_homeManager`, whereas this project selects a specific entry file per entity. Keep that small convention adapter instead of moving every file or recursively collecting hardware modules. Likewise, borrow the reference guide's feature-by-class structure, not its custom builders or generated flake machinery.

## 4. Cut over and verify

- Spike Den with one physical host and its integrated home, then one standalone home. During the spike use an isolated flake evaluation or a temporary output name; never let both builders define the same output. Add the other physical host, `virtmark`, and the Darwin/standalone fixtures before removing the old builder and its redundant imports.
- Publish the standalone homes at Den's top-level `homeConfigurations` (with this pin, `mark@x86_64-linux` and `mark@aarch64-darwin` when both are declared as `mark`). Update `docs/homes.md` and the dev shell command to use the actual per-platform selector. If a caller still needs `legacyPackages.<system>.homeConfigurations.mark`, keep a temporary alias to the Den result, not a second evaluation. Update `README.md`, `docs/hosts.md`, and any VM documentation that refers to the old inventory.
- Add fixture checks for both path forms and precedence, a missing-file diagnostic and opt-out, explicit module and inline option injection, and host/user/home isolation. In particular, assert that Markbook's theme and GUI config do not leak into the standalone home or userless VM, that a host user can contribute a full OS module, and that an inline `options` plus `config` module merges normally. Add a synthetic Darwin host with an integrated user since the root flake currently declares no Darwin hosts.
- Extend `tests/example-flake` (or add a macOS fixture) to evaluate the **unchanged downstream import style** for HM, Darwin, and the overlay, supplying the same companion modules the real consumer uses (e.g. Stylix/Nixvim and nix-homebrew as applicable). Keep the fixture's existing NixOS test and the root flake's overlay/package parity check. Refresh the fixture lock and run it and the actual consumer against the candidate revision before merging. The real Darwin and standalone macOS activation derivations belong on native macOS CI.
- On Linux, evaluate the two NixOS `config.system.build.toplevel.drvPath` values, the Linux `homeConfigurations."mark@x86_64-linux".activationPackage.drvPath`, and both VM targets. Compare selected config values (hostname, state versions, account groups and home paths, theme, HM package/backup options) to the baseline; investigate derivation changes rather than requiring byte-identical paths. Run `nix flake check --no-update-lock-file --no-write-lock-file`, the downstream fixture, and the existing `virtmark` build and SSH/cloud-init smoke test. Use `--all-systems` where cross-platform evaluation works; keep native Darwin checks for profiles that require Darwin during evaluation. Run formatting and review both lockfile diffs.

**Cutover is done** when Den alone produces the configurations, the explicit declarations and conventional files both work, the consumer requires no framework change, and the existing VM still boots. No activation on physical hosts is needed to validate the refactor. Keep this as a revertible wiring change before starting feature ports.

## 5. Port features separately

Move one feature at a time into a Den aspect with `nixos`, `darwin`, `homeManager`, or shared `os` pieces as appropriate. Start with a small cross-class feature once the output checks are in place. Keep upstream imports and feature dependencies next to the feature, and prefer plain module exports or small wrappers for the consumer until there is a concrete reason to publish a Den-specific API. Shrink the legacy aspect and convention adapter only as their callers disappear.

## Reference anchors

- `_den-refactor-plan/den/nix/lib/entities/{host,user,home}.nix` and `modules/policies/flake.nix` in that checkout: entity defaults and output ownership.
- Den's `modules/aspects/batteries/{home-manager,user-aspects,define-user,hostname,import-tree}.nix` and `templates/ci/modules/public/c2-policies-outputs/issue-663-instance-includes.nix`: compatibility, routing, and instance-level includes on the supplied revision.
- Den's `docs/src/content/docs/guides/{from-flake-to-den,declare-hosts,standalone-home-manager}.mdx`: incremental migration and standalone output naming.
- `_den-refactor-plan/dendritic-design-with-flake-parts/`: the example's `modules/hosts/` and `modules/programs/cli-tools [ND]/` show the separation between host selection and features assembled across classes.
