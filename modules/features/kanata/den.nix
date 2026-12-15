{
  den.aspects.kanata.nixos = {
    imports = [ ./nixos.nix ];

    services.kanata.keyboards.internalKeyboard.extraDefCfg = "process-unmapped-keys yes";
  };
}
