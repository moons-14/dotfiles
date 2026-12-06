{ inputs }:
final: _prev: {
  # Stable still has 0.0.17, which rejects Chrome's AV1 slice-buffer ordering.
  nvidia-vaapi-driver =
    final.callPackage "${inputs.nixpkgs-unstable}/pkgs/development/libraries/nvidia-vaapi-driver"
      { };
}
