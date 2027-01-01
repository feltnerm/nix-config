# Shared user registry. Account settings that are true of a person on every
# host that lists them live here; each host stays explicit about which users it
# declares (`den.hosts.<system>.<host>.users.<name>`).
{ den, ... }:
{
  den.users.mark.includes = [
    den.aspects.shell.account

    # Account groups. The `user` class routes these to `users.users.mark` on
    # every host that lists the user. Credentials stay in each host's native
    # `user/<id>.nix`.
    {
      user.extraGroups = [
        "wheel"
        "audio"
        "disk"
        "input"
        "network"
        "networkmanager"
        "systemd-journal"
        "video"
        "uinput"
      ];
    }
  ];
}
