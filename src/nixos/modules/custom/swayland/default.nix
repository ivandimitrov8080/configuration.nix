{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    ;
  cfg = config.custom.swayland;
in
{
  options.custom.swayland = {
    enable = mkEnableOption "enable swayland config";
  };
  config = mkIf cfg.enable {
    custom.graphics.enable = true;
    programs.sway.enable = true;
    programs.sway.package = pkgs.swayfx;
    programs.sway.wrapperFeatures.gtk = true;
    xdg.portal = {
      extraPortals = with pkgs; [
        xdg-desktop-portal-wlr
      ];
      wlr = {
        enable = true;
        settings = {
          screencast = {
            output_name = "HDMI-A-1";
            max_fps = 60;
          };
        };
      };
    };
    environment.systemPackages = with pkgs; [
      brightnessctl
      gimp
      grim
      libnotify
      pwvucontrol
      screenshot
      slurp
      wl-clipboard
      volume
    ];
    security = {
      sudo = {
        extraRules = [
          {
            groups = [ "wheel" ];
            commands = [
              {
                command = "${pkgs.brightnessctl}/bin/brightnessctl";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];
      };
      polkit.enable = true;
      rtkit.enable = true;
    };
  };
}
