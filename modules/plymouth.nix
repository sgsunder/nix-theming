{
  self,
  inputs,
  ...
}: {
  flake.modules.nixos.theming = {
    config,
    pkgs,
    lib,
    ...
  }: {
    options.my.theming = {
      enable = lib.mkEnableOption "desktop theming";
      user = lib.mkOption {
        type = lib.types.str;
        description = "User the theming applies to";
      };
    };

    config = lib.mkIf config.my.theming.enable {
      boot = {
        plymouth.enable = lib.mkDefault true;
        consoleLogLevel = 3;
        loader.systemd-boot.consoleMode = "max";
        kernelParams = [
          "quiet"
          "splash"
          "boot.shell_on_fail"
          "udev.log_priority=3"
          "rd.systemd.show_status=auto"
        ];
      };
    };
  };
}
