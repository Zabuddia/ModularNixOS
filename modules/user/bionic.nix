# LM Studio Bionic (not in nixpkgs, so the official AppImage is wrapped here).
#
# To update: open https://lmstudio.ai/download/bionic/latest/linux/x64 to find
# the newest version, change `version`, then set `hash` to the output of
#   nix hash file Bionic-<version>-x64.AppImage
{ pkgs, ... }:
let
  pname = "bionic";
  version = "1.2.9-2";

  src = pkgs.fetchurl {
    url = "https://bionic-installers.lmstudio.ai/linux/x64/${version}/Bionic-${version}-x64.AppImage";
    hash = "sha256-I+cz6kdwlzuyqvOC7DnmX54htijzPMV29eWJLplGQ6E=";
  };

  contents = pkgs.appimageTools.extractType2 { inherit pname version src; };

  bionic = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs = p: [ p.ocl-icd ];

    extraInstallCommands = ''
      install -Dm444 ${contents}/ai.elementlabs.bionic.desktop -t $out/share/applications
      substituteInPlace $out/share/applications/ai.elementlabs.bionic.desktop \
        --replace-fail 'Exec=AppRun' 'Exec=bionic'

      mkdir -p $out/share/icons
      cp -r ${contents}/usr/share/icons/hicolor $out/share/icons/
    '';
  };
in
{
  home.packages = [ bionic ];
}
