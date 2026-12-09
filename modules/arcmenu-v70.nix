# Backport https://github.com/NixOS/nixpkgs/pull/588459
{...}: {
  flake.modules.nixos.theming = {...}: {
    config.nixpkgs.overlays = [
      (final: prev: let
        arcmenu = prev.gnomeExtensions.arcmenu.overrideAttrs (oldAttrs: rec {
          version = "70.0";
          src = final.fetchFromGitLab {
            owner = "arcmenu";
            repo = "ArcMenu";
            rev = "v${version}";
            hash = "sha256-ir+N1SaR8g+b4CUW0VcTE3PLd7aUGz2coCDqgtZVT/A=";
          };
        });
      in {
        gnomeExtensions = prev.gnomeExtensions // {inherit arcmenu;};
      })
    ];
  };
}
