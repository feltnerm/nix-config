_: {
  den.aspects.yubikey = {
    homeManager.imports = [ ../../home-manager/yubikey/default.nix ];
    fido.homeManager.imports = [ ../../home-manager/yubikey/fido.nix ];
    piv.homeManager.imports = [ ../../home-manager/yubikey/piv.nix ];
  };
}
