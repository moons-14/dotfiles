{
  nix = {
    gc = {
      automatic = true;
      interval = [
        {
          Weekday = 7;
          Hour = 3;
          Minute = 15;
        }
      ];
      options = "--delete-older-than 14d";
    };

    settings.auto-optimise-store = true;
    optimise.automatic = true;
  };
}
