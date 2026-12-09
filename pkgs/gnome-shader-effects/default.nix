{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  glib,
}: let
  versionJSON = lib.importJSON ../../versions/gnome-shader-effects.json;
  uuid = "shader-effects@muratc.com";
in
  stdenvNoCC.mkDerivation {
    pname = "gnome-shell-extension-shader-effects";
    version = "17-unstable-${builtins.substring 0 7 versionJSON.rev}";

    src = fetchFromGitHub {
      inherit (versionJSON) owner repo hash rev;
    };

    nativeBuildInputs = [glib];

    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall
      dir=$out/share/gnome-shell/extensions/${uuid}
      mkdir -p $dir/schemas
      cp metadata.json *.js $dir
      cp schemas/*.xml $dir/schemas
      glib-compile-schemas --strict $dir/schemas
      runHook postInstall
    '';

    passthru = {
      extensionUuid = uuid;
      extensionPortalSlug = "shader-effects";
    };

    meta = with lib; {
      description = "GNOME Shell extension applying GPU shader effects to the desktop";
      homepage = "https://github.com/murat-cileli/gnome-shell-extension-shader-effects";
      license = licenses.gpl2Plus;
      platforms = platforms.linux;
    };
  }
