# nix-theming

Desktop look and feel for NixOS: GNOME extensions and settings, Plasma panels, XFCE panel, boot splash, wallpaper and fastfetch.

Applies to whichever of GNOME, Plasma 6 or XFCE you enable. It does not enable one for you. Requires home-manager as a NixOS module.

## Usage

```nix
{
  inputs.theming.url = "github:sgsunder/nix-theming";

  # In your NixOS configuration
  imports = [inputs.theming.nixosModules.default];
  my.theming = {
    enable = true;
    user = "alice";
  };
  home-manager.users.alice = {
    imports = [inputs.theming.homeModules.default];
    my.wallpaper-file = ./wallpaper.png;
  };
}
```

No wallpapers or avatars are included, so you must supply a wallpaper.

## Options

| Option | Level | Purpose |
|---|---|---|
| `my.theming.enable` | NixOS, home | Home follows NixOS by default |
| `my.theming.user` | NixOS | User the theming applies to |
| `my.avatar-file` | NixOS | Optional. Absolute path to the GNOME profile picture |
| `my.theming.shaderEffectsPackage` | NixOS | Set to `null` to omit |
| `my.wallpaper-file` | home | Required. Absolute path to the wallpaper |
| `my.theming.plasmaGreeting` | home | Plasma launcher greeting |
| `my.theming.ptyxisProfile` | home | Ptyxis profile UUID to style |
| `my.fastfetch.colorGradient{Start,End}` | home | Fastfetch colors |
| `my.fastfetch.gamesPath` | home | Extra disk to report |

Update pins with `nix run .#update-versions`.
