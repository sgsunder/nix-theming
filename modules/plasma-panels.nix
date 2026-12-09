{
  self,
  inputs,
  ...
}: {
  flake.modules.homeManager.nixos-theming = {
    config,
    osConfig,
    pkgs,
    lib,
    ...
  }: let
    plasmoid_andromeda = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
      name = "AndromedaLauncher";
      src = pkgs.fetchFromGitHub {
        owner = "EliverLara";
        repo = "AndromedaLauncher";
        rev = "59aac937ab4b150b93977e187356e97ef952654d";
        sha256 = "sha256-ID0C2MHxJNsN9eKvsKPzpRdAmCEoHRIGJX0ufUjYnWo=";
      };
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/plasma/plasmoids/AndromedaLauncher
        cp -r ./* $out/share/plasma/plasmoids/AndromedaLauncher/
        runHook postInstall
      '';
      passthru.updateScript = pkgs.nix-update-script {};
    });
    plasmoid_transparency = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
      name = "panelTransparencyToggleForPlasma6";
      src = pkgs.fetchFromGitHub {
        owner = "sgsunder";
        repo = "panelTransparencyToggleForPlasma6";
        rev = "739c70ffde6bb7670d57d3507804408ae13edf25";
        sha256 = "sha256-1VKLkGw9jxJvYDoUgkRjnCT6+ol2dJAmppM61lvVOi8=";
      };
      installPhase = ''
        runHook preInstall
        mkdir -p $out/share/plasma/plasmoids/org.kde.panel.transparency.toggle
        cp -r ./* $out/share/plasma/plasmoids/org.kde.panel.transparency.toggle/
        runHook postInstall
      '';
      passthru.updateScript = pkgs.nix-update-script {};
    });
  in {
    options.my.theming.plasmaGreeting = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Greeting shown in the Plasma application launcher";
    };

    config = lib.mkIf (config.my.theming.enable && (osConfig.services.desktopManager.plasma6.enable or false)) {
      home.packages = [
        # Install theme-required fonts
        pkgs.adwaita-fonts
        # Install custom KDE plugins
        plasmoid_andromeda
        plasmoid_transparency
      ];

      programs.plasma.panels = [
        {
          height = 38;
          lengthMode = "fill";
          location = "top";
          opacity = "adaptive";
          widgets = [
            {
              name = "AndromedaLauncher";
              config.General = {
                customButtonImage = "nix-snowflake-white";
                customGreeting = config.my.theming.plasmaGreeting;
                floating = true;
                launcherPosition = 2;
                useCustomButtonImage = true;
              };
            }
            {
              iconTasks = {
                launchers = [
                  "applications:steam.desktop"
                  "preferred://browser"
                  "applications:org.kde.konsole.desktop"
                  "applications:org.kde.dolphin.desktop"
                ];
                appearance.fill = false;
                appearance.highlightWindows = true;
                appearance.indicateAudioStreams = true;
                appearance.rows.multirowView = "never";
                appearance.showTooltips = true;
                behavior.grouping.clickAction = "cycle";
                behavior.grouping.method = "byProgramName";
                behavior.middleClickAction = "newInstance";
                behavior.minimizeActiveTaskOnClick = true;
                behavior.newTasksAppearOn = "right";
                behavior.sortingMethod = "manually";
              };
            }
            {
              panelSpacer = {};
            }
            {
              digitalClock = {
                calendar.firstDayOfWeek = "sunday";
                date.enable = true;
                date.format = "longDate";
                date.position = "besideTime";
                time.format = "12h";
                time.showSeconds = "always";
                timeZone.format = "code";
                font = {
                  family = "Adwaita Mono";
                  size = 10;
                };
              };
            }
            {
              panelSpacer = {};
            }
            {
              systemMonitor = {
                title = "Temperatures";
                showTitle = false;
                showLegend = false;
                displayStyle = "org.kde.ksysguard.textonly";
                sensors = [
                  {
                    name = "cpu/all/averageTemperature";
                    color = "104,0,0";
                    label = "CPU";
                  }
                  {
                    name = "gpu/gpu1/temperature";
                    color = "0,97,0";
                    label = "GPU";
                  }
                ];
              };
            }
            {
              systemTray = {};
            }
            {
              name = "org.kde.panel.transparency.toggle";
              config.General = {
                hideInEditModeEnabled = true;
              };
            }
          ];
        }
      ];
    };
  };
}
