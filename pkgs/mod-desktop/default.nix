{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  autoPatchelfHook,
  imagemagick,
  libsForQt5,
  libxcursor,
  libxrandr,
  ncurses,
  readline,
  alsa-lib,
  dbus,
  desktop-file-utils,
  pipewire,
  qt5,
  shared-mime-info,
}:

stdenv.mkDerivation rec {
  pname = "mod-desktop";
  version = "0.0.13";

  src = fetchurl {
    url = "https://github.com/moddevices/mod-desktop/releases/download/${version}/mod-desktop-${version}-linux-x86_64.tar.xz";
    sha256 = "1ypk29kkgds7sy8r3rypkd4811hl11dls20gravsf9bxpz3lacb3";
  };

  nativeBuildInputs = [
    makeWrapper
    autoPatchelfHook
    desktop-file-utils
    imagemagick
    libsForQt5.wrapQtAppsHook
  ];

  buildInputs = [
    alsa-lib
    dbus
    libxcursor
    libxrandr
    ncurses
    pipewire
    pipewire.jack
    qt5.qtbase
    readline
    shared-mime-info
  ];

  dontBuild = true;
  dontConfigure = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/pkg
    cp -a * $out/pkg

    mkdir $out/bin
    makeWrapper $out/pkg/mod-desktop.run $out/bin/${pname} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath buildInputs} \
      --set QT_PLUGIN_PATH "${qt5.qtbase}/${qt5.qtbase.qtPluginPrefix}" \
      --set QT_QPA_PLATFORM_PLUGIN_PATH "${qt5.qtbase}/${qt5.qtbase.qtPluginPrefix}/platforms"

    # generate icons
    for size in 16 24 32 48 64 128 256; do
      mkdir -p $out/share/icons/hicolor/''${size}x''${size}/apps
      magick mod-desktop/html/img/favicon/favicon.png -resize ''${size}x''${size} \
        $out/share/icons/hicolor/''${size}x''${size}/apps/${pname}.png
    done

    mkdir -p $out/share/applications
    desktop-file-install \
      --set-key=Exec --set-value=$out/bin/mod-desktop \
      --set-key=Icon --set-value=mod-desktop \
      --dir=$out/share/applications \
      mod-desktop.desktop

    runHook postInstall
  '';

  meta = with lib; {
    description = "Open-source modular audio tools for musicians, tinkerers & tone hackers";
    homepage = "https://mod.audio/desktop/";
    license = licenses.agpl3Only;
    maintainers = [ maintainers.yourname ];
    platforms = platforms.linux;
  };
}
