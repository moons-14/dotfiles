{
  config,
  pkgs,
  inputs,
  ...
}:
{
  nixpkgs.overlays = [
    (import ../../../overlays/niri.nix { inherit inputs; })
  ];

  programs.niri = {
    enable = true;
    package = pkgs.niri-unstable;
  };

  # niri-flake supplies the compositor package but does not register its
  # user units with NixOS. Without this, Ly cannot start niri-session.
  systemd.packages = [ config.programs.niri.package ];

  # Restarting the compositor during switch-to-configuration kills the Ly
  # session and leaves the new niri without an active seat, so the screen
  # goes blank. Pick up a new niri at the next login instead.
  systemd.user.services.niri = {
    restartIfChanged = false;
    enableDefaultPath = false;
  };
}
