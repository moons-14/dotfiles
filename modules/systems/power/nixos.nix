{
  boot.kernelParams = [ "mem_sleep_default=deep" ];

  powerManagement = {
    enable = true;
    powertop.enable = true;
  };

  services = {
    power-profiles-daemon.enable = true;
    tlp.enable = false;
    upower.enable = true;
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchDocked = "ignore";
      HandleLidSwitchExternalPower = "suspend";
      LidSwitchIgnoreInhibited = "no";
    };
  };
}
