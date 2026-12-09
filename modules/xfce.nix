{...}: {
  flake.modules.homeManager.nixos-theming = {
    config,
    osConfig,
    lib,
    ...
  }: {
    config = lib.mkIf (config.my.theming.enable && (osConfig.services.xserver.desktopManager.xfce.enable or false)) {
      xfconf.enable = true;
      xfconf.settings = {
        xfce4-desktop."backdrop/screen0/monitorrdp0/workspace0/last-image" = "${config.my.wallpaper-file}";
        xfce4-desktop."desktop-icons/style" = 0;
        xfce4-panel = {
          "panels/dark-mode" = true;
          "panels" = [1];
          "panels/panel-1/position-locked" = true;
          "panels/panel-1/position" = "p=6;x=102;y=19";
          "panels/panel-1/icon-size" = 0;
          "panels/panel-1/size" = 30;
          "panels/panel-1/length" = 100;
          "panels/panel-1/plugin-ids" = [1 2];
          "plugins/plugin-1" = "applicationsmenu";
          "plugins/plugin-1/show-button-title" = false;
          "plugins/plugin-2" = "tasklist";
          "plugins/plugin-2/grouping" = false;
          "plugins/plugin-2/show-handle" = false;
        };
      };
    };
  };
}
