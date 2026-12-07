{
  nix = {
    gc.automatic = false;
    settings.auto-optimise-store = true;
    optimise = {
      automatic = true;
      dates = [ "weekly" ];
    };
  };
}
