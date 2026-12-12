{ stdenv
, lib
, fetchurl
, autoPatchelfHook
, makeWrapper
, makeDesktopItem
, libX11
, libXext
, libXi
, libXrender
, libXtst
, cairo
, harfbuzz
, pango
, atk
, gdk-pixbuf
, gtk3
, fontconfig
, glib
, libnotify
, mesa
, alsa-lib
, pulseaudio
, avahi
, libayatana-appindicator
, libayatana-indicator
, ayatana-ido
, libdbusmenu
, libsecret
, zlib
, ...
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "audiorelay";
  version = "1.0.0-alpha09";

  src = fetchurl {
    url = "https://dl.audiorelay.net/setups/linux/audiorelay-${finalAttrs.version}-x64.tar.gz";
    hash = "sha256-p5t47OHyVv7xfnbU8qYl5TCof4tcQDaiiuvLNV7GhUc=";
  };

  sourceRoot = ".";

  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  dontBuild = true;
  dontConfigure = true;

  buildInputs = [
    # X11 + GTK stack (auto-injected)
    libX11 libXext libXi libXrender libXtst
    cairo harfbuzz pango atk gdk-pixbuf gtk3
    fontconfig glib libnotify mesa

    # Audio + networking
    alsa-lib pulseaudio avahi

    # Ayatana indicators
    libayatana-appindicator
    libayatana-indicator
    ayatana-ido
    libdbusmenu

    # Misc
    libsecret
    zlib
  ];

  desktopItem = makeDesktopItem {
    name = "audiorelay";
    desktopName = "AudioRelay";
    exec = "audiorelay";
    icon = "audiorelay";
    comment = "Stream audio between devices";
    categories = [ "AudioVideo" "Audio" "Network" ];
  };

  installPhase = ''
    runHook preInstall

    install -Dm755 AudioRelay/bin/AudioRelay \
      $out/libexec/audiorelay/bin/AudioRelay

    cp -r AudioRelay/* $out/libexec/audiorelay/

    # Keep relative paths in the bundled launcher rooted at the application tree.
    makeWrapper $out/libexec/audiorelay/bin/AudioRelay $out/bin/audiorelay \
      --chdir $out/libexec/audiorelay \
      --set JAVA_HOME $out/libexec/audiorelay/lib/runtime \
      --prefix PATH : "$out/libexec/audiorelay/lib/runtime/bin"

    install -Dm644 AudioRelay/lib/AudioRelay.png \
      $out/share/icons/hicolor/512x512/apps/audiorelay.png

    install -Dm644 ${finalAttrs.desktopItem}/share/applications/audiorelay.desktop \
      $out/share/applications/audiorelay.desktop

    runHook postInstall
  '';

  meta = with lib; {
    description = "Stream audio between your devices";
    homepage = "https://audiorelay.net/";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "audiorelay";
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
})
