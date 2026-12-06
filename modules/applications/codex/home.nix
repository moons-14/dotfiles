{ inputs, pkgs, ... }:
{
  programs.codex = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex;
    mutableSettings = true;
    settings = builtins.fromTOML (builtins.readFile ./config.toml);

    skills = {
      grilling = inputs.skills + "/skills/productivity/grilling";
    };
  };
}
