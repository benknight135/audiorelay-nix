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
, libglvnd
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
    # Libraries referenced by the bundled ELF objects' DT_NEEDED entries.
    libX11 libXext libXi libXrender libXtst
    cairo harfbuzz pango atk gdk-pixbuf gtk3
    fontconfig glib libnotify mesa
    libglvnd

    # Audio and service libraries used by the bundled native integrations.
    alsa-lib pulseaudio avahi

    # Ayatana indicator support used by the desktop tray integration.
    libayatana-appindicator
    libayatana-indicator
    ayatana-ido
    libdbusmenu

    # Other directly linked runtime libraries.
    libsecret
    zlib
  ];

  # These integrations are loaded by name at runtime rather than necessarily
  # appearing in every ELF object's DT_NEEDED list.  Keep their library
  # directories in the patched RPATH without ignoring any unresolved SONAMEs.
  runtimeDependencies = [
    alsa-lib
    pulseaudio
    libnotify
    libayatana-appindicator
    libayatana-indicator
    ayatana-ido
    libdbusmenu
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
