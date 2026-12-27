# Cursor, using the nixpkgs-unstable packaging with a newer upstream release.
#
# To update: open https://api2.cursor.sh/updates/api/download/stable/linux-x64/cursor
# for the newest version and downloadUrl, change `version` and `url`, then set
# `hash` to the one printed by
#   nix store prefetch-file <url>
{ unstablePkgs, ... }:
let
  version = "3.36.4";

  cursor = unstablePkgs.code-cursor.overrideAttrs (old: {
    inherit version;

    src = unstablePkgs.appimageTools.extract {
      pname = "cursor";
      inherit version;
      src = unstablePkgs.fetchurl {
        url = "https://downloads.cursor.com/production/5bc9968f8fd296fb222e9752a5194c9ae05aa76c/linux/x64/Cursor-3.36.4-x86_64.AppImage";
        hash = "sha256-zdMbKsaQMf1i9I07PgtzmyN8Ya2bbEgo8qkTakJa2dg=";
      };
    };

    sourceRoot = "cursor-${version}-extracted/usr/share/cursor";

    # Newer Cursor releases moved the bundled ripgrep that nixpkgs replaces.
    # Remove this once nixpkgs-unstable has caught up.
    postPatch = builtins.replaceStrings
      [ "@vscode/ripgrep/bin/rg" ]
      [ "@cursor/ripgrep-linux-x64/bin/rg" ]
      old.postPatch;
  });
in
{
  home.packages = [ cursor ];
}
