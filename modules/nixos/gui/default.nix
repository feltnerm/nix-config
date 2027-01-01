{
  # Native-option guards for the GUI stack. These apply even when a host does
  # not select the Den `desktop.system` aspect; actual activation stays opt-in.
  imports = [
    ./defaults.nix
    ./fonts.nix
  ];
}
