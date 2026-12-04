{
  description = "Physical NixOS desktop with an NVIDIA GPU";

  includes = [
    "profiles.platform.desktop"
    "hardwares.nvidia"
  ];
}
