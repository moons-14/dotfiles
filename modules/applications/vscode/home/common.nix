{ pkgs, lib, ... }:
let
  vsc = pkgs.vscode-extensions;
  inherit (lib) recursiveUpdate;

  # nixpkgs links the extension's writable `temp` dir to /tmp itself. VS Code's
  # shared process walks ~/.vscode/extensions and follows that link into all of
  # /tmp (including `result` links to whole NixOS closures), runs out of V8 heap
  # a few minutes after start and crashes, taking extension management (git,
  # marketplace) down with it. Point it at a dedicated dir instead. The
  # directory is created by systemd-tmpfiles, so this applies only on Linux.
  inherit (pkgs.stdenv.hostPlatform) isLinux;
  jupyterTempDir = "/tmp/vscode-jupyter";
  jupyter =
    if isLinux then
      vsc.ms-toolsai.jupyter.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          rm temp
          ln -s ${jupyterTempDir} temp
        '';
      })
    else
      vsc.ms-toolsai.jupyter;

  layers = {
    common = {
      extensions =
        (with vsc; [
          dracula-theme.theme-dracula
          ms-vscode-remote.vscode-remote-extensionpack
          dbaeumer.vscode-eslint
          esbenp.prettier-vscode
          ms-vscode-remote.remote-containers
          ms-vscode-remote.remote-ssh
          github.vscode-github-actions
          github.vscode-pull-request-github
          streetsidesoftware.code-spell-checker
          ms-ceintl.vscode-language-pack-ja
          mkhl.direnv
          usernamehw.errorlens
        ])
        ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
          {
            name = "hadolint";
            publisher = "exiasr";
            version = "1.2.0";
            hash = "sha256-gHCt8bEi1YECL0k4n2Maj4vgG9VdapiyS24ttBq27Uw=";
          }
        ];
      userSettings = {
        "workbench.colorTheme" = "Dracula";
        "window.autoDetectColorScheme" = false;
        "editor.formatOnSave" = true;
        "editor.defaultFormatter" = "esbenp.prettier-vscode";
        "git.enableSmartCommit" = true;
        "files.autoSave" = "onFocusChange";
        "git.confirmSync" = false;
        "github.copilot.nextEditSuggestions.enabled" = true;
        "json.schemaDownload.trustedDomains" = {
          "https://schemastore.azurewebsites.net/" = true;
          "https://raw.githubusercontent.com/microsoft/vscode/" = true;
          "https://raw.githubusercontent.com/devcontainers/spec/" = true;
          "https://www.schemastore.org/" = true;
          "https://json.schemastore.org/" = true;
          "https://json-schema.org/" = true;
          "https://developer.microsoft.com/json-schemas/" = true;
          "https://biomejs.dev" = true;
        };
        "github.copilot.enable" = {
          "*" = true;
        };
        "editor.inlineSuggest.enabled" = true;
        "github.copilot.nextEditSuggestions.fixes" = true;
        "editor.suggestOnTriggerCharacters" = true;
        "editor.quickSuggestions" = {
          other = true;
          comments = false;
          strings = true;
        };
        "git.autofetch" = true;
        "workbench.editor.enablePreview" = false;
        "files.exclude" = {
          "**/.direnv" = true;
          "**/.direnv/**" = true;
        };
        "search.exclude" = {
          "**/.direnv" = true;
          "**/.direnv/**" = true;
        };
      };
    };

    web = {
      extensions =
        (with vsc; [
          lokalise.i18n-ally
          bradlc.vscode-tailwindcss
          prisma.prisma
          hashicorp.terraform
          yoavbls.pretty-ts-errors
          vitest.explorer
        ])
        ++ pkgs.vscode-utils.extensionsFromVscodeMarketplace [
          {
            name = "pnpm-catalog-lens";
            publisher = "antfu";
            version = "1.0.2";
            hash = "sha256-zPbmPm1hcUab4v54TzYdYhQ71BRvnJHBkkZ9JFR6zS4=";
          }
        ];
      userSettings = { };
    };

    web-biome = {
      extensions = with vsc; [ biomejs.biome ];
      userSettings = {
        "editor.defaultFormatter" = "biomejs.biome";
        "[typescript]"."editor.defaultFormatter" = "biomejs.biome";
        "[typescriptreact]"."editor.defaultFormatter" = "biomejs.biome";
      };
    };

    web-oxc = {
      extensions = with vsc; [
        oxc.oxc-vscode
      ];
      userSettings = {
        "editor.defaultFormatter" = "oxc.oxc-vscode";
        "[typescript]"."editor.defaultFormatter" = "oxc.oxc-vscode";
        "[typescriptreact]"."editor.defaultFormatter" = "oxc.oxc-vscode";
      };
    };

    nix = {
      extensions = with vsc; [
        jnoortheen.nix-ide
      ];
      userSettings = {
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = lib.getExe pkgs.nixd;
        "nix.serverSettings" = {
          nixd = {
            formatting.command = [ (lib.getExe pkgs.nixfmt) ];
          };
        };

        "[nix]" = {
          "editor.defaultFormatter" = "jnoortheen.nix-ide";
          "editor.formatOnSave" = true;
        };
      };
    };

    infrastructure = {
      extensions = with vsc; [
        hashicorp.terraform
        redhat.vscode-yaml
        ms-azuretools.vscode-docker
        tamasfe.even-better-toml
      ];
      userSettings = {
        "files.associations" = {
          "*.tf" = "terraform";
          "*.tfvars" = "terraform-vars";
        };
        "[terraform]" = {
          "editor.defaultFormatter" = "hashicorp.terraform";
          "editor.formatOnSave" = true;
          "editor.tabSize" = 2;
        };
        "[terraform-vars]" = {
          "editor.defaultFormatter" = "hashicorp.terraform";
          "editor.formatOnSave" = true;
          "editor.tabSize" = 2;
        };
        "[yaml]" = {
          "editor.defaultFormatter" = "redhat.vscode-yaml";
          "editor.tabSize" = 2;
        };
        "[toml]"."editor.defaultFormatter" = "tamasfe.even-better-toml";
        "yaml.format.enable" = true;
        "files.watcherExclude" = {
          "**/.terraform/**" = true;
        };
        "search.exclude" = {
          "**/.terraform/**" = true;
          "**/*.tfstate" = true;
          "**/*.tfstate.*" = true;
        };
      };
    };

    jupyter = {
      extensions = with vsc; [
        jupyter
        ms-python.python
      ];
      userSettings = { };
    };

    java = {
      extensions = with vsc; [
        vscjava.vscode-java-pack
        sonarsource.sonarlint-vscode
        vscjava.vscode-java-debug
        redhat.java
      ];
      userSettings = {
        "java.jdt.ls.java.home" = "${pkgs.jdk25.home}";
        "java.configuration.runtimes" = [
          {
            name = "JavaSE-25";
            path = "${pkgs.jdk25.home}";
            default = true;
          }
        ];
        "editor.codeLens" = true;
        "java.debug.settings.enableRunDebugCodeLens" = true;
        "java.jdt.ls.vmargs" = "-Xms256m -Xmx2G -XX:+UseG1GC -XX:+UseStringDeduplication";
        "java.configuration.updateBuildConfiguration" = "interactive";
        "java.maven.downloadSources" = true;
        "java.eclipse.downloadSources" = true;
        "maven.executable.path" = "${pkgs.maven}/bin/mvn";
        "[java]" = {
          "editor.defaultFormatter" = "redhat.java";
        };
      };
    };

    rust = {
      extensions = with vsc; [
        rust-lang.rust-analyzer
        vadimcn.vscode-lldb
        fill-labs.dependi
        tamasfe.even-better-toml
      ];
      userSettings = {
        "[rust]" = {
          "editor.defaultFormatter" = "rust-lang.rust-analyzer";
          "editor.formatOnSave" = true;
          "editor.codeActionsOnSave" = {
            "source.organizeImports" = "explicit";
            "source.fixAll" = "explicit";
          };
        };
        "rust-analyzer.checkOnSave" = true;
        "rust-analyzer.check.command" = "clippy";
        "rust-analyzer.cargo.buildScripts.enable" = true;
        "rust-analyzer.procMacro.enable" = true;
        "rust-analyzer.cargo.targetDir" = true;
        "rust-analyzer.lens.enable" = true;
        "rust-analyzer.lens.implementations.enable" = true;
        "rust-analyzer.lens.references.adt.enable" = true;
        "rust-analyzer.lens.references.enumVariant.enable" = true;
        "rust-analyzer.lens.references.method.enable" = true;
        "rust-analyzer.lens.references.trait.enable" = true;
        "files.watcherExclude" = {
          "**/target/**" = true;
        };
        "search.exclude" = {
          "**/target/**" = true;
        };
      };
    };
  };

  combine =
    layersList:
    builtins.foldl'
      (acc: layer: {
        extensions = acc.extensions ++ layer.extensions;
        userSettings = recursiveUpdate acc.userSettings layer.userSettings;
      })
      {
        extensions = [ ];
        userSettings = { };
      }
      layersList;

  mkProfile = combine;
in
{
  # The jupyter extension's `temp` link target (see jupyterTempDir above).
  systemd.user.tmpfiles.rules = lib.mkIf isLinux [ "d ${jupyterTempDir} 0700 - - -" ];

  programs.vscode = {
    enable = true;
    argvSettings = {
      locale = "ja";
      "enable-crash-reporter" = false;
    };

    profiles = {
      default = mkProfile [ layers.common ];
      nix = mkProfile [
        layers.common
        layers.nix
      ];
      web = mkProfile [
        layers.common
        layers.web
        layers.web-biome
      ];
      web-oxc = mkProfile [
        layers.common
        layers.web
        layers.web-oxc
      ];
      infrastructure = mkProfile [
        layers.common
        layers.nix
        layers.infrastructure
      ];
      jupyter = mkProfile [
        layers.common
        layers.jupyter
      ];
      java = mkProfile [
        layers.common
        layers.java
      ];
      rust = mkProfile [
        layers.common
        layers.rust
      ];
    };
  };
}
