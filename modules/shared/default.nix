{
  # Shared settings for Nix "systems" (NixOS and nix-darwin). Plain module with
  # no Den dependency; import it wherever both classes apply.
  imports = [ ./system.nix ];
}
