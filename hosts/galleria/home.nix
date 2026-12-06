{
  lib,
  config,
  ...
}:
let
  primaryOutputs = [
    {
      criteria = "HDMI-A-1";
      status = "enable";
      position = "0,0";
      scale = 1.5;
    }
    {
      criteria = "DP-1";
      status = "enable";
      position = "2560,0";
    }
  ];
in
{
  # This desktop is permanently connected to AC power.
  systemd.user.services.swayidle.Service.Environment = [
    "SWAYIDLE_ASSUME_AC=1"
  ];

  programs.noctalia.settings.plugin_settings."moons/codexbar-usage".provider = "claude";

  services.kanshi = {
    enable = true;

    settings = [
      {
        profile = {
          name = "galleria";

          outputs = primaryOutputs ++ [
            {
              criteria = "DP-2";
              status = "enable";
              position = "5120,0";
              scale = 1.5;
            }
          ];
        };
      }
      {
        profile = {
          name = "galleria-two-monitors";
          outputs = primaryOutputs;
        };
      }
    ];
  };

  home.file.".wallpapers" = {
    source = lib.mkForce (
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Pictures/wallpapers"
    );

    recursive = lib.mkForce false;
  };
}
