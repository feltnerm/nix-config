{ inputs, lib, ... }:
{
  imports = [
    inputs.pkgs-by-name-for-flake-parts.flakeModule
  ];
  perSystem =
    { config, pkgs, ... }:
    let
      overlay = inputs.self.overlays.default;
      overlayPkgs = pkgs.extend overlay;
      packageNames = builtins.attrNames config.packages;
      overlayNames = builtins.attrNames (overlay overlayPkgs pkgs);
      missing = lib.subtractLists overlayNames packageNames;
      extra = lib.subtractLists packageNames overlayNames;
      mismatched = builtins.filter (
        name: config.packages.${name}.drvPath != overlayPkgs.${name}.drvPath
      ) packageNames;
      showNames = names: if names == [ ] then "(none)" else lib.concatStringsSep ", " names;
    in
    {
      pkgsDirectory = ../pkgs;

      checks.overlay-package-parity =
        if missing != [ ] || extra != [ ] then
          throw ''
            Package and default overlay exports differ:
              Missing from overlay: ${showNames missing}
              Only in overlay: ${showNames extra}
          ''
        else if mismatched != [ ] then
          throw "Packages with different derivations in the default overlay: ${showNames mismatched}"
        else
          pkgs.runCommand "overlay-package-parity" { } "touch $out";
    };
}
