{
  config,
  lib,
  ...
}:
{
  services.yubikey-agent.enable = lib.mkDefault true;

  # yubikey-agent owns the SSH agent when PIV is active. Gate this on the
  # effective service option so disabling the agent restores gpg-agent.
  services.gpg-agent.enable = lib.mkIf config.services.yubikey-agent.enable (lib.mkForce false);
}
