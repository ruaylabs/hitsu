{ lib
, stdenv
, fetchurl
, dpkg
, autoPatchelfHook
, wrapGAppsHook3
, gtk3
, webkitgtk_4_1
, libsoup_3
, glib
, glib-networking
, dbus
, gdk-pixbuf
, cairo
, xorg
, wayland
,
}:

stdenv.mkDerivation rec {
  pname = "hitsu";
  version = "0.13.4";

  # Upstream currently publishes Linux binaries only for x86_64.
  src = fetchurl {
    url = "https://github.com/ruaylabs/hitsu/releases/download/v${version}/Hitsu_${version}_amd64.deb";
    sha256 = "130b161465c20800c69249e332f369b246b985618c749aebd809123f59ba1aee";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
    libsoup_3
    glib
    glib-networking
    dbus
    gdk-pixbuf
    cairo
    stdenv.cc.cc.lib
  ];

  # Clipboard backends load these libraries dynamically.
  runtimeDependencies = map lib.getLib [
    xorg.libX11
    xorg.libxcb
    wayland
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    cp -r usr/bin usr/share "$out/"
    substituteInPlace "$out/share/applications/Hitsu.desktop" \
      --replace-fail 'Categories=' 'Categories=Utility;Security;'
    runHook postInstall
  '';

  # Do not wrap the native host: Linux peer authentication checks its actual
  # executable path. Keep it beside the wrapped desktop application's ELF.
  postFixup = ''
    wrapGApp "$out/bin/hitsu"
  '';

  meta = {
    description = "Native desktop password manager for KeePass databases";
    homepage = "https://github.com/ruaylabs/hitsu";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "hitsu";
  };
}
