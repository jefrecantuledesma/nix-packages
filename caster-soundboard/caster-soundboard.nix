{ lib
, stdenv
, cmake
, ninja
, pkg-config
, qt6
, ffmpeg
, pulseaudio
, systemd
, wrapGAppsHook3
, gtk3
, gsettings-desktop-schemas
, fetchFromGitHub
}:

stdenv.mkDerivation rec {
  pname = "caster-soundboard";
  version = "2.2.0";

  src = fetchFromGitHub {
    owner = "covarianttensor";
    repo = "CasterSoundboard";
    tag = "v${version}";
    hash = "sha256-KpqsparnvlvRsfnt677XtFtfLPSATntuVdj4+3qfsYU=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
    wrapGAppsHook3
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtwayland
    # Qt's GTK3 platform theme (native file dialogs) needs GSettings schemas
    gtk3
    gsettings-desktop-schemas
  ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DBUILD_TESTING=OFF"
    "-DCASTER_VERSION=${version}"
  ];

  qtWrapperArgs = [
    "--suffix PATH : ${lib.makeBinPath [ ffmpeg pulseaudio systemd ]}"
  ];

  # Wrap only once: fold the GApps environment (XDG_DATA_DIRS with GSettings
  # schemas, GIO modules, etc.) into the Qt wrapper instead of double-wrapping.
  dontWrapGApps = true;
  preFixup = ''
    qtWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  meta = with lib; {
    description = "A touch-first soundboard for hot-keying and playing audio sound effects and music tracks";
    homepage = "https://github.com/covarianttensor/CasterSoundboard";
    license = licenses.lgpl3Plus;
    platforms = platforms.linux;
    mainProgram = "CasterSoundboard";
  };
}
