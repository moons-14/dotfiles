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
}
