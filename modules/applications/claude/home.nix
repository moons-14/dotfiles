{ inputs, pkgs, ... }:
{
  programs.claude-code = {
    enable = true;
    package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
    mutableSettings = true;

    settings = {
      language = "japanese";
      model = "claude-opus-5-5";
      modelSettings."claude-opus-5-5".effortLevel = "low";

      statusLine = {
        type = "command";
        command = "bun x ccusage statusline --no-offline";
        padding = 0;
      };
    };

    skills = {
      grilling = inputs.skills + "/skills/productivity/grilling";
    };
  };
}
