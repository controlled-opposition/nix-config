{
  flake.modules.homeManager.wallpaper =
    { lib, pkgs, ... }:
    let
      wallpapers = {
        "21j38m.jpg" = "sha256-UGGn1YVs12TH10nMqh7acBk97SRVCb+IJOCyEukYeZo=";
        "42xge6.png" = "sha256-cNxcj1i2rXCwvZ6/uVuXVK5jXruyNPk+TR1A6LzCQ2o=";
        "qr3mk7.png" = "sha256-sXk+1j2OHtj2swhuEblRxyU9QY8Cj1y0yyRH9gPJuDY=";
      };
    in
    {
      home.file = lib.mapAttrs' (
        file: hash:
        lib.nameValuePair "Pictures/Wallpapers/wallhaven-${file}" {
          source = pkgs.fetchurl {
            url = "https://w.wallhaven.cc/full/${builtins.substring 0 2 file}/wallhaven-${file}";
            inherit hash;
          };
        }
      ) wallpapers;
    };
}
