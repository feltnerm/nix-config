_: {
  den.aspects.home-yubikey.homeManager.imports = [ ../../home-manager/yubikey/default.nix ];
  den.aspects.home-yubikey-fido.homeManager.imports = [ ../../home-manager/yubikey/fido.nix ];
  den.aspects.home-yubikey-piv.homeManager.imports = [ ../../home-manager/yubikey/piv.nix ];
}
