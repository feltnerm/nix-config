{
  den.aspects.kanata.nixos = {
    imports = [ ../../../../modules/nixos/kanata/config.nix ];

    services.kanata.keyboards.internalKeyboard.extraDefCfg = "process-unmapped-keys yes";
  };
}
