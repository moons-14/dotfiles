{
  config,
  lib,
  ...
}:
let
  nvidia = config.my.hardwares.nvidia.enable;
  features = [
    "MiddleClickAutoscroll"
  ]
  ++ (
    if nvidia then
      [
        "AcceleratedVideoDecodeLinuxGL"
        "VaapiOnNvidiaGPUs"
      ]
    else
      [
        "AcceleratedVideoDecoder"
        "AcceleratedVideoDecodeLinuxGL"
        "PlatformHEVCDecoderSupport"
      ]
  );
in
{
  programs.google-chrome = {
    enable = true;

    commandLineArgs = [
      "--enable-features=${lib.concatStringsSep "," features}"
      "--use-gl=angle"
      "--use-angle=gl"
    ]
    ++ lib.optionals nvidia [ "--ignore-gpu-blocklist" ];
  };

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "text/html" = "google-chrome.desktop";
      "x-scheme-handler/http" = "google-chrome.desktop";
      "x-scheme-handler/https" = "google-chrome.desktop";
    };
  };
}
