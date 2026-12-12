{
  config,
  lib,
  pkgs,
  ...
}:
let
  lanzaboote = config.boot.lanzaboote or { };
  secureBoot = lanzaboote.enable or false;
  esp = config.boot.loader.efi.efiSysMountPoint;
in
lib.mkMerge [
  (lib.mkIf (!secureBoot) {
    boot.loader.systemd-boot.memtest86.enable = true;
  })

  # Lanzaboote has no memtest option, and Secure Boot refuses an unsigned
  # image. Sign Memtest86+ with the enrolled db key and add a systemd-boot
  # entry outside the ESP directories that Lanzaboote garbage-collects.
  (lib.mkIf secureBoot {
    systemd.services.memtest-esp = {
      description = "Install signed Memtest86+ on the ESP";
      wantedBy = [ "multi-user.target" ];

      unitConfig = {
        RequiresMountsFor = esp;
        ConditionPathExists = lanzaboote.privateKeyFile;
      };

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };

      path = [
        pkgs.coreutils
        pkgs.sbsigntool
      ];

      script = ''
        dir=${esp}/EFI/memtest86
        entries=${esp}/loader/entries
        install -d "$dir" "$entries"

        sbsign \
          --key ${lanzaboote.privateKeyFile} \
          --cert ${lanzaboote.publicKeyFile} \
          --output "$dir/memtest.efi.tmp" \
          ${pkgs.memtest86plus.efi}
        mv "$dir/memtest.efi.tmp" "$dir/memtest.efi"

        printf '%s\n' \
          'title Memtest86+' \
          'efi /EFI/memtest86/memtest.efi' \
          'sort-key z_memtest' \
          >"$entries/memtest86.conf.tmp"
        mv "$entries/memtest86.conf.tmp" "$entries/memtest86.conf"
      '';
    };
  })
]
