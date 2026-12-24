{ fetchurl, stdenvNoCC }:
let
  version = "2026.12.16";
  releases = {
    aarch64-linux = {
      platform = "linux-arm64-musl";
      sha256 = "248ff967c1ef1a96ea69fe4aa94c138c5b86fa00ac3c2feae7774fb1f4cc079e";
    };
    x86_64-linux = {
      platform = "linux-x64-musl";
      sha256 = "a2d7f681e9e704a519f2e95f61f9602cc7977b33c58411667575e3974981debf";
    };
    aarch64-darwin = {
      platform = "macos-arm64";
      sha256 = "a1dfc4c8035be4b7d49f7c059cc5a665c218076b190fd05bec1965667d598eea";
    };
    x86_64-darwin = {
      platform = "macos-x64";
      sha256 = "248ceb83def1a85710169efc05f4e177058da86c2aa283c09b94a06066657bd3";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "mise";
  inherit version;

  src = fetchurl {
    url = "https://github.com/jdx/mise/releases/download/v${version}/mise-v${version}-${release.platform}";
    inherit (release) sha256;
  };

  dontUnpack = true;
  meta.mainProgram = "mise";
  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/mise"
    runHook postInstall
  '';
}
