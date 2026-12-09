{inputs, ...}: {
  flake.modules.homeManager.nixos-theming = {
    config,
    osConfig,
    lib,
    ...
  }: {
    imports = [inputs.plasma-manager.homeModules.plasma-manager];

    config = lib.mkIf (config.my.theming.enable && (osConfig.services.desktopManager.plasma6.enable or false)) {
      programs.plasma.enable = true;

      programs.plasma.workspace = {
        theme = "breeze-dark";
        colorScheme = "BreezeDark";
        lookAndFeel = "org.kde.breezedark.desktop";
        iconTheme = null;
        wallpaper = config.my.wallpaper-file;
        wallpaperFillMode = "preserveAspectCrop";
      };

      # Configure Dolphin
      programs.plasma.configFile.dolphinrc = {
        "General"."BrowseThroughArchives" = true;
        "General"."RememberOpenedTabs" = false;
        "General"."ShowSelectionToggle" = false;
        "General"."ShowStatusBar" = "FullWidth";
      };
    };
  };
}
