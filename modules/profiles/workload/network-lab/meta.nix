{
  description = "Network lab and hardware console and debugging environment";

  includes = [
    "services.docker"
    "applications.nanokvm-usb"
    "applications.pulseview"
  ];
}
