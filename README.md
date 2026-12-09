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
    my.theming.wallpapers.mine = ./wallpaper.png;
    my.wallpaper = "mine";
  };
}
```

No wallpapers or avatars are included, so you must supply a wallpaper.

## Options

| Option | Level | Purpose |
|---|---|---|
| `my.theming.enable` | NixOS, home | Home follows NixOS by default |
| `my.theming.user` | NixOS | User the theming applies to |
| `my.theming.avatars`, `my.avatar` | NixOS | Profile pictures by name, and the selected one |
| `my.theming.shaderEffectsPackage` | NixOS | Set to `null` to omit |
| `my.theming.wallpapers`, `my.wallpaper` | home | Wallpapers by name, and the selected one |
| `my.theming.plasmaGreeting` | home | Plasma launcher greeting |
| `my.theming.ptyxisProfile` | home | Ptyxis profile UUID to style |
| `my.fastfetch.colorGradient{Start,End}` | home | Fastfetch colors |
| `my.fastfetch.gamesPath` | home | Extra disk to report |

Update pins with `nix run .#update-versions`.
