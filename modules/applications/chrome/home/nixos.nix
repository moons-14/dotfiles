{
  config,
  lib,
  ...
}:
let
  # Use Chrome's default decoder selection on NVIDIA, where forced VA-API failed on AV1.
  features = [
    "MiddleClickAutoscroll"
  ]
  ++ lib.optionals (!config.my.hardwares.nvidia.enable) [
    "AcceleratedVideoDecoder"
    "AcceleratedVideoDecodeLinuxGL"
    "PlatformHEVCDecoderSupport"
  ];
in
{
  programs.google-chrome = {
    enable = true;

    commandLineArgs = [
      "--enable-features=${lib.concatStringsSep "," features}"
      "--use-gl=angle"
      "--use-angle=gl"
    ];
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
