{ lib
, stdenv
, cmake
, ninja
, pkg-config
, qt6
, ffmpeg
, pulseaudio
, systemd
, fetchFromGitHub
}:

stdenv.mkDerivation rec {
  pname = "Caster Soundboard";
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
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtwayland
  ];

  cmakeFlags = [
    "-DCMAKE_BUILD_TYPE=Release"
    "-DBUILD_TESTING=OFF"
    "-DCASTER_VERSION=${version}"
  ];

  qtWrapperArgs = [
    "--suffix PATH : ${lib.makeBinPath [ ffmpeg pulseaudio systemd ]}"
  ];

  meta = with lib; {
    description = "A touch-first soundboard for hot-keying and playing audio sound effects and music tracks";
    homepage = "https://github.com/covarianttensor/CasterSoundboard";
    license = licenses.lgpl3Plus;
    platforms = platforms.linux;
    mainProgram = "CasterSoundboard";
  };
}
