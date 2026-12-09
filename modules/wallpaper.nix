{...}: {
  flake.modules.homeManager.nixos-theming = {
    osConfig,
    lib,
    ...
  }: {
    options.my = {
      theming.enable = lib.mkEnableOption "desktop theming";
      wallpaper-file = lib.mkOption {
        type = lib.types.path;
        description = "Absolute path to the wallpaper";
      };
    };

    config.my.theming.enable = lib.mkDefault (osConfig.my.theming.enable or false);
  };
}
