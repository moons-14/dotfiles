{ pkgs, ... }:
{
  fonts.packages = [ pkgs.noto-fonts-cjk-sans ];

  services.kmscon = {
    enable = true;

    config = {
      font-name = "Noto Sans Mono CJK JP";
      xkb-layout = "jp";
    };
  };
}
