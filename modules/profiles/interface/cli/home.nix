{ lib, pkgs, ... }:
{
  home.packages =
    with pkgs;
    [
      bat
      duf
      dust
      eza
      fd
      fzf
      jq
      lsof
      nurl
      ripgrep
      tio
      unrar
      tcpdump
      nmap
    ]
    ++ lib.optionals stdenv.hostPlatform.isLinux [
      iw
      lm_sensors
      psmisc
      strace
      traceroute
    ];
}
