{ config, pkgs, lib, ... }:

{
  services.tor = {
    enable = true;
    client.enable = true;
  };

  environment.systemPackages = with pkgs; [ torsocks ];
}