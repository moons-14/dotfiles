{
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;

    settings = {
      # Capture through DRM/KMS with CAP_SYS_ADMIN instead of the XDG portal,
      # which needs an interactive ScreenCast approval at every login under
      # niri and labwc because their portals lack RemoteDesktop.
      capture = "kms";
      locale = "ja";
    };
  };
}
