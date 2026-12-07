{ lib, ... }:
{
  services.fprintd.enable = true;
  security = {
    polkit.enable = true;
    pam.services = {
      polkit-1.fprintAuth = true;
      login.fprintAuth = false;
      sudo.fprintAuth = true;
      greetd.fprintAuth = lib.mkForce false;
      ly.fprintAuth = lib.mkForce false;
    };
  };
}
