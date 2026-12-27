# Unsloth Desktop (the app is not in nixpkgs, so the official .deb is wrapped here).
#
# On first launch the app downloads its own Python backend into ~/.unsloth.
# Both expect a normal Linux file layout, hence the FHS environment.
#
# To update: pick the newest release at https://github.com/unslothai/unsloth/releases,
# change `version`, then set `hash` to the output of
#   nix hash file Unsloth-Desktop-Ubuntu.deb
{ pkgs, ... }:
let
  pname = "unsloth-studio";
  version = "0.1.942-beta";

  unwrapped = pkgs.stdenvNoCC.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version;

    src = pkgs.fetchurl {
      url = "https://github.com/unslothai/unsloth/releases/download/v${version}/Unsloth-Desktop-Ubuntu.deb";
      hash = "sha256-97hyXDq2pLuVT/GTqgsnKRYdToACs/qsjGKEdNuP1yo=";
    };

    nativeBuildInputs = [ pkgs.dpkg ];
    dontFixup = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r usr/bin usr/lib usr/share $out/
      runHook postInstall
    '';
  };

  unsloth = pkgs.buildFHSEnv {
    inherit pname version;

    targetPkgs = p: [
      unwrapped

      # Desktop app
      p.webkitgtk_4_1
      p.gtk3
      p.gdk-pixbuf
      p.cairo
      p.pango
      p.glib
      p.glib-networking
      p.libsoup_3
      p.dbus
      p.libayatana-appindicator
      p.gst_all_1.gstreamer
      p.gst_all_1.gst-plugins-base
      p.gst_all_1.gst-plugins-good
      p.gst_all_1.gst-plugins-bad
      p.xdg-utils

      # Backend installer and Python wheels
      p.stdenv.cc
      p.stdenv.cc.cc.lib
      p.zlib
      p.openssl
      p.curl
      p.curl.dev
      p.cacert
      p.git
      p.cmake
      p.gnumake
      p.unzip
      p.pciutils
      p.iproute2
      p.procps
      p.bubblewrap
      p.vulkan-loader
      p.libGL
    ];

    profile = ''
      export GIO_EXTRA_MODULES=/usr/lib/gio/modules
      # The Python that Unsloth downloads cannot find NixOS's CA certificates by itself
      export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
    '';

    runScript = "/usr/bin/unsloth-studio";

    extraInstallCommands = ''
      mkdir -p $out/share
      ln -s ${unwrapped}/share/applications $out/share/applications
      ln -s ${unwrapped}/share/icons $out/share/icons
    '';
  };
in
{
  home.packages = [ unsloth ];
}
