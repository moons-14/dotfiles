{ lib, pkgs, ... }:
let
  deviceName = "VXE VXE Mouse 1K Dongle Mouse";
in
{
  services.evremap = {
    enable = true;

    settings = {
      device_name = deviceName;

      remap = [
        {
          input = [ "BTN_SIDE" ];
          output = [ "KEY_LEFTMETA" ];
        }
        {
          input = [ "BTN_EXTRA" ];
          output = [ "BTN_SIDE" ];
        }
      ];
    };
  };

  # Skip startup and retries while the dongle is absent.
  systemd.services.evremap.serviceConfig.ExecCondition =
    pkgs.writeShellScript "evremap-device-present" ''
      exec ${lib.getExe pkgs.gnugrep} -Fqsx -- ${lib.escapeShellArg deviceName} /sys/class/input/event*/device/name
    '';

  services.udev.extraRules = ''
    SUBSYSTEM=="input", KERNEL=="event*", ATTRS{name}=="${deviceName}", TAG+="systemd", ENV{SYSTEMD_WANTS}+="evremap.service"
  '';
}
