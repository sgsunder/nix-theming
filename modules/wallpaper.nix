{...}: {
  flake.modules.homeManager.nixos-theming = {
    config,
    osConfig,
    lib,
    ...
  }: let
    cfg = config.my.theming;
  in {
    options.my = with lib; {
      theming = {
        enable = mkEnableOption "desktop theming";
        wallpapers = mkOption {
          type = types.attrsOf types.path;
          default = {};
          description = "Available wallpapers by name";
        };
      };
      wallpaper = mkOption {
        type = types.str;
        default = "nix";
        description = "Selected wallpaper, a key of my.theming.wallpapers";
      };
      wallpaper-file = mkOption {
        type = types.path;
        description = "The actual wallpaper file";
      };
    };

    config = lib.mkMerge [
      {my.theming.enable = lib.mkDefault (osConfig.my.theming.enable or false);}
      (lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.wallpapers ? ${config.my.wallpaper};
            message = "my.wallpaper must be one of: ${toString (lib.attrNames cfg.wallpapers)}";
          }
        ];

        my.wallpaper-file = lib.mkForce (builtins.path {
          path = cfg.wallpapers.${config.my.wallpaper};
          name = "wallpaper-${config.my.wallpaper}";
        });
      })
    ];
  };
}
