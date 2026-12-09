{
  self,
  inputs,
  ...
}: {
  flake.modules.homeManager.nixos-theming = {
    config,
    pkgs,
    lib,
    ...
  }: let
    colorA = "#51bcfe";
    colorB = "#abff4a";
    colorC = "#ff8f45";
    inherit (config.my.fastfetch) colorGradientStart colorGradientEnd;
    # TOML natively parses hex integers (0xFF = 255), avoiding a manual digit lookup table.
    hexByte = s: o: (builtins.fromTOML "v = 0x${builtins.substring o 2 s}").v;
    parseHex = hex: let
      h = builtins.substring 1 6 hex;
    in {
      r = hexByte h 0;
      g = hexByte h 2;
      b = hexByte h 4;
    };
    # Linearly interpolates n "R;G;B" triplets between two #RRGGBB endpoints.
    mkGradientRgb = start: end: n: let
      s = parseHex start;
      e = parseHex end;
      # Integer division truncates toward zero. Acceptable for 0-255 channel values.
      lerp = a: b: i: a + (b - a) * i / (n - 1);
      mkStep = i: "${toString (lerp s.r e.r i)};${toString (lerp s.g e.g i)};${toString (lerp s.b e.b i)}";
    in
      builtins.genList mkStep n;
    mkAnsiRgb = hex: let
      c = parseHex hex;
    in "38;2;${toString c.r};${toString c.g};${toString c.b}";
    # The builtin nixos logo has six arm colors, alternate between the endpoints.
    logoColors = lib.listToAttrs (builtins.genList (
        i:
          lib.nameValuePair (toString (i + 1)) (mkAnsiRgb (
            if lib.mod i 2 == 0
            then colorGradientStart
            else colorGradientEnd
          ))
      )
      6);
  in {
    options.my.fastfetch = {
      colorGradientStart = lib.mkOption {
        type = lib.types.strMatching "#[0-9a-fA-F]{6}";
        default = "#5277C3";
        description = "Gradient start color as #RRGGBB.";
      };
      colorGradientEnd = lib.mkOption {
        type = lib.types.strMatching "#[0-9a-fA-F]{6}";
        default = "#7EBAE4";
        description = "Gradient end color as #RRGGBB.";
      };
      gamesPath = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Games filesystem to report disk usage for.";
      };
    };

    config.programs.fastfetch = lib.mkIf config.my.theming.enable {
      enable = true;
      settings = {
        logo = {
          type = "sixel";
          source = "nixos";
          padding = {right = 2;};
          color = logoColors;
        };
        display = {
          separator = " ";
          constants = let
            # Wrapping in JSON quotes causes fromJSON to unescape \uXXXX sequences.
            j = s: builtins.fromJSON "\"${s}\"";
            mkGradient = start: end: n:
              map (rgb: j "\\u001b[38;2;${rgb}m\\u001B[1m") (mkGradientRgb start end n);
          in
            (mkGradient colorGradientStart colorGradientEnd 10)
            ++ [
              "┌──────"
              "───────"
              "──────┐"
            ];
          percent = {
            type = 9;
            color = {
              green = colorA;
              yellow = colorB;
              red = colorC;
            };
          };
        };
        modules = let
          # Produces a fastfetch format placeholder that references display.constants by 1-based index.
          mkColor = color: (
            "{$" + (toString color) + "}"
          );
          # Safe to use lib.fixedWidthString here because space is 1 byte (unlike multi-byte box chars).
          rightPad = str:
            str + (lib.fixedWidthString (12 - builtins.stringLength str) " " "");
          mkKey = color: name: (
            (mkColor color) + "├ ${rightPad name}"
          );
          mkEndKey = color: name: (
            (mkColor color) + "└ ${rightPad name}"
          );
          mkDivider = colors: name: let
            n = builtins.length colors;
            get = i: builtins.elemAt colors i;
            paddedName = let
              # lib.fixedWidthString measures bytes, so the multi-byte divider char overflows any target width.
              dashes = lib.concatStrings (builtins.genList (_: "─") (10 - builtins.stringLength name));
            in " ${name} ${dashes}";
            # Indices 3..(n-2) are the interior block segments between the name and the closing bracket.
            midSegs = lib.concatStrings (
              map (i: (mkColor (get i)) + "{$12}") (lib.range 3 (n - 2))
            );
          in {
            type = "custom";
            format =
              (mkColor (get 0))
              + "{$11}"
              + (mkColor (get 1))
              + "{$12}"
              + (mkColor (get 2))
              + paddedName
              + midSegs
              + (mkColor (get (n - 1)))
              + "{$13}";
          };
          mkForwardDivider = mkDivider (lib.range 1 9);
          mkReverseDivider = mkDivider (lib.reverseList (lib.range 2 10));
        in
          [
            (mkForwardDivider "Hardware")
            {
              type = "host";
              key = mkKey 1 "PC";
            }
            {
              type = "board";
              key = mkKey 2 "Board";
            }
            {
              type = "cpu";
              key = mkKey 3 "CPU";
            }
            {
              type = "gpu";
              key = mkKey 4 "GPU";
            }
            {
              type = "display";
              key = mkKey 5 "Display";
            }
            {
              type = "sound";
              key = mkKey 6 "Sound";
            }
            {
              type = "battery";
              key = mkKey 7 "Battery";
              format = "{manufacturer} {model-name} ({capacity})";
            }
            {
              type = "memory";
              key = mkKey 8 "Memory";
              percent = {
                type = 3;
                green = 30;
                yellow = 70;
              };
            }
            {
              type = "disk";
              key =
                if config.my.fastfetch.gamesPath == null
                then mkEndKey 9 "NixOS"
                else mkKey 9 "NixOS";
              folders = ["/"];
              percent = {
                type = 3;
                green = 30;
                yellow = 70;
              };
            }
          ]
          ++ lib.optional (config.my.fastfetch.gamesPath != null) {
            type = "disk";
            key = mkEndKey 10 "Games";
            folders = [config.my.fastfetch.gamesPath];
            percent = {
              type = 3;
              green = 30;
              yellow = 70;
            };
          }
          ++ [
            (mkReverseDivider "Software")
            {
              type = "os";
              key = mkKey 10 "Distro";
              format = "{name} {build-id} ({codename}) {arch}";
            }
            {
              type = "kernel";
              key = mkKey 9 "Kernel";
            }
            {
              type = "bios";
              key = mkKey 8 "Bios";
            }
            {
              type = "packages";
              key = mkKey 7 "Packages";
            }
            {
              type = "shell";
              key = mkKey 6 "Shell";
            }
            {
              type = "terminalfont";
              key = mkKey 6 "Term Font";
            }
            {
              type = "de";
              key = mkKey 5 "DE";
            }
            {
              type = "lm";
              key = mkKey 5 "Login";
            }
            {
              type = "wm";
              key = mkKey 5 "Window";
            }
            {
              type = "wmtheme";
              key = mkKey 4 "Theme";
            }
            {
              type = "font";
              key = mkKey 3 "Font";
            }
            {
              type = "opengl";
              key = mkKey 2 "OpenGL";
            }
            {
              type = "vulkan";
              key = mkEndKey 1 "Vulkan";
            }
            (mkForwardDivider "Time")
            {
              type = "DateTime";
              key = mkKey 1 "Date/Time";
            }
            {
              type = "uptime";
              key = mkEndKey 2 "Uptime";
            }
          ];
      };
    };
  };
}
