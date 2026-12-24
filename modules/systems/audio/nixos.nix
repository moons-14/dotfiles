{
  inputs,
  pkgs,
  ...
}:
let
  unstable = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in
{
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    package = unstable.pipewire;

    alsa = {
      enable = true;
      support32Bit = true;
    };

    pulse.enable = true;
    wireplumber.enable = true;
  };

  # services.pipewire.jack.enable is deprecated because it exports the JACK
  # libraries globally through LD_LIBRARY_PATH. Run JACK clients through the
  # pw-jack wrapper instead.
  environment.systemPackages = [ unstable.pipewire.jack ];
}
