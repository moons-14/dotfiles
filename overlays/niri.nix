{ inputs }:
final: prev:
let
  niriNixpkgs = inputs.niri-flake.inputs.nixpkgs.legacyPackages.${final.stdenv.hostPlatform.system};
in
# niri-flake's prebuilt niri links an older glibc than the system Mesa
# requires, so Mesa's GBM driver fails to load and Intel/AMD outputs stay
# black. Build niri against the system nixpkgs instead.
inputs.niri-flake.overlays.niri final prev
// {
  # niri still binds libdisplay-info 0.2, which nixpkgs 26.11 removed.
  libdisplay-info_0_2 = final.libdisplay-info.overrideAttrs {
    version = "0.2.0";
    inherit (niriNixpkgs.libdisplay-info_0_2) src;
  };
}
