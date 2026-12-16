# Profiles

Profiles are host-selectable compositions of independently owned units. They
describe why a group of units is enabled; application, service, system, and
hardware configuration remains in its owning unit.

## Layers

| Namespace    | Purpose                                                 | Compatibility   |
| ------------ | ------------------------------------------------------- | --------------- |
| `base`       | Invariants required by every host                       | NixOS and macOS |
| `interface`  | Command-line and graphical ways to operate a host       | Per-profile     |
| `platform`   | NixOS foundation and physical or virtual hardware shape | NixOS           |
| `workload`   | Optional activities performed on a host                 | Per-profile     |
| `networking` | Network roles and topology                              | Per-profile     |
| `security`   | Optional security and secret-management policies        | Per-profile     |

`base` contains the shared Nix foundation plus the universally available CLI
tools (Atuin, tealdeer, trippy, and xh). A unit belongs there only when it is
required on every supported host.

## Compatibility

| Profile                              | Supported host class                      |
| ------------------------------------ | ----------------------------------------- |
| `base`                               | NixOS, macOS                              |
| `interface.minimal`                  | NixOS, macOS with Home Manager            |
| `interface.cli`                      | NixOS, macOS with Home Manager            |
| `interface.gui`                      | NixOS, macOS with Home Manager            |
| `interface.macos`                    | macOS                                     |
| `interface.linux-desktop`            | NixOS with Home Manager                   |
| `interface.labwc`                    | NixOS with Home Manager                   |
| `interface.niri`                     | NixOS with Home Manager                   |
| `platform.nixos`                     | NixOS                                     |
| `platform.desktop`                   | Physical NixOS desktop                    |
| `platform.laptop`                    | Physical NixOS laptop                     |
| `platform.nvidia-desktop`            | Physical NixOS desktop with an NVIDIA GPU |
| `platform.thinkpad-x1`               | Intel ThinkPad X1 running NixOS           |
| `workload.circuit-simulation`        | x86_64 NixOS with Home Manager            |
| `workload.development`               | NixOS, macOS with Home Manager            |
| `workload.game`                      | NixOS, macOS                              |
| `workload.game-development`          | x86_64 NixOS with Home Manager, macOS     |
| `workload.machine-learning`          | NixOS with Home Manager                   |
| `workload.network-lab`               | NixOS                                     |
| `workload.personal`                  | NixOS, macOS with Home Manager            |
| `workload.remote-access`             | NixOS, macOS                              |
| `workload.server`                    | NixOS, macOS with Home Manager            |
| `workload.camera`                    | NixOS                                     |
| `networking.tailscale-client`        | NixOS, macOS                              |
| `networking.tailscale-subnet-router` | NixOS                                     |
| `security.fingerprint`               | NixOS, macOS                              |
| `security.secrets`                   | NixOS, macOS                              |
| `security.secure-boot`               | NixOS                                     |
| `security.tpm-storage`               | NixOS with a host-defined LUKS device     |

Select independent concerns independently in `hosts/default.nix`. For example,
a NixOS desktop can combine `interface.labwc` and `interface.niri` to provide
both sessions while sharing `interface.linux-desktop` and `interface.gui`.
The shared Linux desktop profile provides the common desktop applications and
session-independent services; both session profiles select ly. The laptop
platform selects niri as Ly's default session, while the desktop platform
selects labwc. A daily-use macOS development machine can combine
`interface.macos`, `workload.development`, and `workload.personal`. Hardware
support does not implicitly select an interface or workload.

`platform.nixos` selects the shared network foundation and the clatd service.
Laptop and desktop platform profiles inherit both. The network foundation
uses systemd-resolved with DNS supplied by DHCP or other network configuration.
When no DNS servers are configured, it falls back to `1.1.1.1`.

`platform.desktop` and `platform.laptop` add a Memtest86+ boot menu entry. With
Secure Boot, `systems.boot.memtest` signs the image with the Lanzaboote db key
at `boot.lanzaboote.pkiBundle` and installs it on the ESP at boot and on switch.

`interface.minimal` provides SSH client access and key generation, Nano, htop,
btop, fastfetch, unzip, wget, Direnv, Git, GnuPG, nh, tmux, Zellij, and Zsh for
remote administration. `interface.cli` includes that baseline and adds the
configured Neovim, Yazi, and the remaining interactive command-line tools.

`workload.machine-learning` provides the Hugging Face Hub CLI for hosts used
to download and publish machine learning models and datasets.

`workload.circuit-simulation` provides stable Wine with WoW64 support through
`wineWow64Packages.stable` for manually installed LTspice. It is selected by
x1g13 and galleria. LTspice and Wine prefixes remain managed manually in the
user's home directory; the profile installs only Wine.

`workload.development` provides Claude Code and Claude Desktop on x1g13, galleria,
and m2. Claude Desktop uses the Linux beta from the locked llm-agents input on
NixOS and the `claude` Homebrew cask on macOS. It also provides the Incus
command-line client for managing local or remote Incus servers. On NixOS it
includes `systems.binfmt`, which registers QEMU emulation for `aarch64-linux`
so those hosts can build aarch64 derivations.

`workload.game-development` provides Unity Hub using the official Nixpkgs
`unityhub` package on x86_64 NixOS and the `unity-hub` Homebrew cask on macOS.
It is selected by x1g13 independently of `workload.game` and
`workload.development`. Nixpkgs supplies the FHS environment and Unity 6 runtime
libraries; launch installed Editors through Hub to use that environment.

The locked Nixpkgs does not package the Unity Editor itself. After activating
the configuration, open Hub, sign in, and activate the appropriate Unity license.
Install **6000.0.72f1** from the
[official release page](https://unity.com/releases/editor/whats-new/6000.0.72f1)
using its **Install** button to open Hub. Add build-support modules in Hub as
needed. Editor versions, modules, downloads, and license state are managed by
Hub in the user's home directory, not pinned or installed by the flake. Verify
the installed version in Hub and create/open a project to check Editor startup.

`workload.network-lab` provides the Docker service, the NanoKVM-USB desktop
client with serial-port access, and the PulseView logic analyzer with the
libsigrok udev rules for USB device access.
It is selected by galleria and x1g13.

`workload.remote-access` enables OpenSSH for remote shell access.
`workload.server` enables OpenSSH and the Docker application unit.

`workload.personal` provides Chrome and Firefox on both NixOS and macOS.
Firefox uses Home Manager on NixOS and a Homebrew cask on macOS.

`workload.personal` provides Pear Desktop on both NixOS and macOS. Home Manager
enables performance improvements, synced lyrics, tracker blocking, the album
color theme, and custom output-device selection while preserving user-owned
settings such as the selected device.

`workload.personal` provides ActivityWatch for local activity tracking. On
NixOS, its server and Wayland-compatible watcher run as Home Manager user
services. On macOS, the Homebrew cask starts at login.

On NixOS, `workload.game` provides Steam with Valve Proton and Proton-GE,
Protontricks, Wayland-compatible Steam Input, GameMode, Gamescope, and MangoHud.
Enabling Steam also activates the 32-bit graphics and PipeWire support required
by older games. On macOS the same profile currently provides the portable game
applications that support that host class.

`security.tpm-storage` deliberately does not own a disk identifier. A host that
selects it must define `boot.initrd.luks.devices.cryptroot.device` in its
machine-specific NixOS module.
