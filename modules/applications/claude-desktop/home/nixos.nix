{ inputs, pkgs, ... }:
{
  home.packages = [
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop
  ];

  xdg.mimeApps = {
    associations.added."x-scheme-handler/claude" = "com.anthropic.Claude.desktop";
    defaultApplications."x-scheme-handler/claude" = "com.anthropic.Claude.desktop";
  };
}
