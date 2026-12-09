{...}: {
  flake.modules.nixos.theming = {
    config,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.my.theming;
  in {
    options.my.avatar = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Selected GNOME user profile picture, a key of my.theming.avatars";
    };

    options.my.theming = {
      avatars = lib.mkOption {
        type = lib.types.attrsOf lib.types.path;
        default = {};
        description = "Available profile pictures by name";
      };
      shaderEffectsPackage = lib.mkOption {
        type = lib.types.nullOr lib.types.package;
        default = pkgs.callPackage ../pkgs/gnome-shader-effects {};
        defaultText = lib.literalExpression "pkgs.callPackage ./pkgs/gnome-shader-effects {}";
        description = "GNOME shader effects extension, null to omit";
      };
    };

    config = lib.mkIf (cfg.enable && config.services.desktopManager.gnome.enable) {
      assertions = [
        {
          assertion = config.my.avatar == null || cfg.avatars ? ${config.my.avatar};
          message = "my.avatar must be one of: ${toString (lib.attrNames cfg.avatars)}";
        }
      ];

      systemd.tmpfiles.settings."10-gnome-avatar" = lib.mkIf (config.my.avatar != null) (let
        icon = "/var/lib/AccountsService/icons/${cfg.user}";
      in {
        ${icon}."L+".argument = "${builtins.path {
          path = cfg.avatars.${config.my.avatar};
          name = "avatar-${config.my.avatar}";
        }}";
        "/var/lib/AccountsService/users/${cfg.user}"."f+".argument = "[User]\nIcon=${icon}\n";
      });

      environment.systemPackages = with pkgs.gnomeExtensions;
        [
          alphabetical-app-grid
          appindicator
          arcmenu
          auto-accent-colour
          blur-my-shell
          color-picker
          dash-in-panel
          just-perfection
          open-bar
          panel-date-format
          quick-settings-audio-devices-hider
          quick-settings-audio-devices-renamer
          undecorate
          vitals
        ]
        ++ lib.optional (cfg.shaderEffectsPackage != null) cfg.shaderEffectsPackage;
    };
  };

  flake.modules.homeManager.nixos-theming = {
    config,
    osConfig,
    pkgs,
    lib,
    ...
  }: let
    cfg = config.my.theming;
  in {
    options.my.theming.ptyxisProfile = lib.mkOption {
      type = lib.types.str;
      default = "66e6fe432dd80f1a425098946a8a6b33";
      description = "UUID of the Ptyxis profile to style";
    };

    config = lib.mkIf (cfg.enable && (osConfig.services.desktopManager.gnome.enable or false)) {
      home.packages = [pkgs.firefox-gnome-theme];

      dconf.enable = true;
      dconf.settings = with lib.hm.gvariant;
        lib.mkMerge [
          {
            "org/gnome/Ptyxis/Profiles/${cfg.ptyxisProfile}" = lib.mkDefault {
              opacity = mkDouble "0.85";
            };

            "org/gnome/TextEditor" = lib.mkDefault {
              style-scheme = "stylix";
            };

            "org/gnome/desktop/background" = {
              color-shading-type = lib.mkForce "solid";
              picture-uri = lib.mkForce "file://${config.my.wallpaper-file}";
              picture-uri-dark = lib.mkForce "file://${config.my.wallpaper-file}";
            };

            "org/gnome/shell/extensions/auto-accent-colour" = lib.mkDefault {
              disable-cache = false;
              hide-indicator = true;
              highlight-mode = true;
            };

            "org/gnome/shell/extensions/blur-my-shell" = lib.mkDefault {
              hacks-level = 1;
              settings-version = 2;
            };

            "org/gnome/shell/extensions/blur-my-shell/appfolder" = lib.mkDefault {
              brightness = 1.0;
              sigma = 85;
            };

            "org/gnome/shell/extensions/blur-my-shell/applications" = lib.mkDefault {
              blur = false;
              blacklist = [
                "Plank"
                "com.desktop.ding"
                "Conky"
                ".gamescope-wrapped"
                "steam_app_*"
                "steam_app_2694490"
                "Ryubing"
              ];
              dynamic-opacity = false;
              enable-all = true;
              opacity = 230;
              sigma = 85;
            };

            "org/gnome/shell/extensions/blur-my-shell/dash-to-dock" = lib.mkDefault {
              blur = false;
              override-background = true;
              pipeline = "pipeline_default_rounded";
              sigma = 85;
              brightness = 1.0;
              static-blur = false;
              style-dash-to-dock = 0;
              unblur-in-overview = true;
            };

            "org/gnome/shell/extensions/blur-my-shell/panel" = lib.mkDefault {
              blur = false;
              override-background = true;
              pipeline = "pipeline_default";
              sigma = 85;
              brightness = 1.0;
              static-blur = false;
            };

            "org/gnome/shell/extensions/blur-my-shell/coverflow-alt-tab" = lib.mkDefault {
              pipeline = "pipeline_default";
            };

            "org/gnome/shell/extensions/blur-my-shell/lockscreen" = lib.mkDefault {
              pipeline = "pipeline_default";
            };

            "org/gnome/shell/extensions/blur-my-shell/overview" = lib.mkDefault {
              pipeline = "pipeline_default";
            };

            "org/gnome/shell/extensions/blur-my-shell/popup" = lib.mkDefault {
              sigma = 0;
              style-popup = 2;
            };

            "org/gnome/shell/extensions/blur-my-shell/screenshot" = lib.mkDefault {
              pipeline = "pipeline_default";
            };

            "org/gnome/shell/extensions/blur-my-shell/dash-to-panel" = lib.mkDefault {
              blur-original-panel = false;
            };

            "org/gnome/shell/extensions/blur-my-shell/hidetopbar" = lib.mkDefault {
              compatibility = false;
            };

            "org/gnome/shell/extensions/openbar" = lib.mkDefault {
              auto-bgalpha = false;
              autofg-bar = false;
              autofg-menu = false;
              autohg-bar = true;
              balpha = mkDouble "0.0";
              bg-change = true;
              bgalpha = mkDouble "0.0";
              bgalpha-wmax = mkDouble "0.26";
              bgcolor = ["0.000" "0.000" "0.000"];
              bgcolor-wmax = ["0.000" "0.000" "0.000"];
              bguri = lib.mkForce "file://${config.my.wallpaper-file}";
              bradius = mkDouble "25.0";
              bwidth = mkDouble "0.0";
              candyalpha = mkDouble "1.0";
              candybar = false;
              cust-margin-wmax = true;
              dark-bgcolor = ["0.000" "0.000" "0.000"];
              dark-bgcolor-wmax = ["0.000" "0.000" "0.000"];
              dark-bguri = lib.mkForce "file://${config.my.wallpaper-file}";
              default-font = "Sans 12";
              gradient = false;
              light-bguri = lib.mkForce "file://${config.my.wallpaper-file}";
              margin-wmax = mkDouble "0.0";
              menustyle = false;
              neon = false;
              wmaxbar = true;
            };

            "org/gnome/shell/extensions/user-theme" = lib.mkDefault {
              name = "Stylix";
            };

            "org/gnome/desktop/interface" = lib.mkMerge [
              (lib.mkDefault {
                color-scheme = "prefer-dark";
                enable-hot-corners = false;
              })
              (lib.mkIf config.home.pointerCursor.enable {
                cursor-theme = lib.mkForce config.home.pointerCursor.name;
                cursor-size = lib.mkForce config.home.pointerCursor.size;
              })
            ];

            "org/gnome/mutter" = {
              dynamic-workspaces = false;
              edge-tiling = false;
            };

            "org/gnome/shell" = {
              disable-user-extensions = lib.mkForce false;
              disable-extension-version-validation = lib.mkForce true;
              favorite-apps = lib.mkDefault [];
              enabled-extensions = lib.mkDefault [
                "auto-accent-colour@Wartybix"
                "blur-my-shell@aunetx"
                "openbar@neuromorph"
                "shader-effects@muratc.com"
                "AlphabeticalAppGrid@stuarthayhurst"
                "appindicatorsupport@rgcjonas.gmail.com"
                "arcmenu@arcmenu.com"
                "color-picker@tuberry"
                "dash-in-panel@fthx"
                "just-perfection-desktop@just-perfection"
                "panel-date-format@keiii.github.com"
                "quicksettings-audio-devices-hider@marcinjahn.com"
                "quicksettings-audio-devices-renamer@marcinjahn.com"
                "undecorate@sun.wxg@gmail.com"
                "Vitals@CoreCoding.com"
              ];
            };

            "org/gnome/shell/extensions/appindicator" = lib.mkDefault {
              icon-brightness = 0.0;
              icon-contrast = 0.0;
              icon-opacity = 240;
              icon-saturation = 0.0;
              icon-size = 0;
              legacy-tray-enabled = true;
              tray-pos = "right";
            };

            "org/gnome/shell/extensions/arcmenu" = lib.mkDefault {
              menu-button-icon = "resource:///org/gnome/shell/extensions/arcmenu/icons/scalable/actions/distro-nixos-symbolic.svg";
              distro-icon = 22;
              search-entry-border-radius = 25;
              menu-layout = "runner";
            };

            "org/gnome/Ptyxis" = lib.mkDefault {
              default-profile-uuid = cfg.ptyxisProfile;
              profile-uuids = [cfg.ptyxisProfile];
            };

            "org/gnome/desktop/wm/keybindings" = lib.mkDefault {
              switch-to-workspace-1 = [];
              switch-to-workspace-2 = [];
              switch-to-workspace-3 = [];
              switch-to-workspace-4 = [];
              switch-to-workspace-5 = [];
              switch-to-workspace-6 = [];
              switch-to-workspace-7 = [];
              switch-to-workspace-8 = [];
              switch-to-workspace-9 = [];
              switch-to-workspace-10 = [];
              switch-to-workspace-11 = [];
              switch-to-workspace-12 = [];

              switch-to-workspace-left = [];
              switch-to-workspace-right = [];
              switch-to-workspace-up = [];
              switch-to-workspace-down = [];
              switch-to-workspace-last = [];

              toggle-on-all-workspaces = [];
              move-to-workspace-1 = [];
              move-to-workspace-2 = [];
              move-to-workspace-3 = [];
              move-to-workspace-4 = [];
              move-to-workspace-5 = [];
              move-to-workspace-6 = [];
              move-to-workspace-7 = [];
              move-to-workspace-8 = [];
              move-to-workspace-9 = [];
              move-to-workspace-10 = [];
              move-to-workspace-11 = [];
              move-to-workspace-12 = [];

              move-to-workspace-last = [];
              move-to-workspace-left = [];
              move-to-workspace-right = [];
              move-to-workspace-up = [];
              move-to-workspace-down = [];
              move-to-monitor-left = [];
              move-to-monitor-right = [];
              move-to-monitor-up = [];
              move-to-monitor-down = [];

              cycle-group = [];
              cycle-group-backward = [];
              cycle-windows = [];
              cycle-windows-backward = [];
              cycle-panels = [];
              cycle-panels-backward = [];

              raise-or-lower = [];
              raise = [];
              lower = [];

              maximize-vertically = [];
              maximize-horizontally = [];

              move-to-corner-nw = [];
              move-to-corner-ne = [];
              move-to-corner-sw = [];
              move-to-corner-se = [];
              move-to-side-n = [];
              move-to-side-s = [];
              move-to-side-e = [];
              move-to-side-w = [];
              move-to-center = [];
              always-on-top = [];

              switch-input-source = [];
              switch-input-source-backward = [];
            };

            "org/gnome/desktop/wm/preferences" = lib.mkDefault {
              num-workspaces = 1;
            };

            "org/gnome/shell/extensions/alphabetical-app-grid" = lib.mkDefault {
              folder-order-position = "start";
            };

            "org/gnome/shell/extensions/color-picker" = lib.mkDefault {
              auto-copy = true;
              color-picker-shortcut = ["<Control><Super>c"];
              enable-format = true;
              enable-notify = false;
              enable-shortcut = true;
              enable-sound = false;
              enable-systray = true;
              notify-sound = mkUint32 1;
              notify-style = mkUint32 0;
            };

            "org/gnome/shell/extensions/dash-in-panel" = lib.mkDefault {
              button-margin = 6;
              center-dash = false;
              colored-dot = false;
              icon-size = 20;
              move-date = false;
              panel-height = 36;
              show-activities = false;
              show-apps = false;
              show-dash = false;
              show-label = true;
              show-running = true;
            };

            "org/gnome/shell/extensions/just-perfection" = lib.mkDefault {
              events-button = false;
              quick-settings-airplane-mode = false;
              quick-settings-dark-mode = false;
              quick-settings-night-light = false;
              screen-sharing-indicator = false;
              weather = false;
              workspace = false;
              workspace-popup = true;
              workspaces-in-app-grid = true;
              world-clock = false;
            };

            "org/gnome/shell/extensions/panel-date-format" = lib.mkDefault {
              format = "%b %d | %I:%M %p";
            };

            "org/gnome/shell/extensions/vitals" = lib.mkDefault {
              alphabetize = true;
              fixed-widths = true;
              hide-icons = false;
              hide-zeros = true;
              hot-sensors = [
                # "_processor_usage_"
                "_memory_usage_"
                # "_gpu#1_usage_"
                "__temperature_avg__"
                # "_network_lo_"
                # "_storage_free_"
              ];
              icon-style = 0;
              include-static-gpu-info = false;
              include-static-info = false;
              memory-measurement = 1;
              menu-centered = true;
              position-in-panel = 2;
              show-fan = false;
              show-gpu = true;
              show-memory = true;
              show-network = true;
              show-processor = true;
              show-storage = true;
              show-system = true;
              show-temperature = true;
              show-voltage = false;
              use-higher-precision = false;
            };

            "org/gnome/shell/keybindings" = lib.mkDefault {
              focus-active-notification = [];
              screenshot = ["Print"];
              screenshot-window = [];
              shift-overview-down = [];
              shift-overview-up = [];
              show-screen-recording-ui = [];
              show-screenshot-ui = ["<Shift>Print"];
              toggle-application-view = ["Home"];
              toggle-message-tray = ["<Super>s"];
              toggle-quick-settings = ["<Super>a"];
            };
          }
        ];
    };
  };
}
