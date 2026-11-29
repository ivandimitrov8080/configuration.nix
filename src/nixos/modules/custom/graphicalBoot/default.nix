{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    ;
  cfg = config.custom.graphicalBoot;
in
{
  options.custom.graphicalBoot = {
    enable = mkEnableOption "enable graphical boot config";
    themeFile = mkOption {
      type = types.str;
      default = "/etc/plymouth/themes/catppuccin-mocha/catppuccin-mocha.plymouth";
      description = ''
        Plymouth theme file passed to the greeter.
      '';
    };
  };

  config = mkIf cfg.enable {
    services.greetd = {
      enable = true;
      settings = {
        default_session =
          let
            greeter = lib.getExe pkgs.ndlm;
            themeArg = "--theme-file ${cfg.themeFile}";
          in
          {
            command = lib.mkForce "${greeter} ${themeArg}";
            user = "greeter";
          };
      };
    };
    boot = {
      consoleLogLevel = 0;
      kernelParams = [
        "fbcon=nodefer"
        "vt.global_cursor_default=0"
        "quiet"
        "splash"
        "boot.shell_on_fail"
        "loglevel=3"
        "rd.systemd.show_status=false"
        "rd.udev.log_level=3"
        "udev.log_priority=3"
      ];
      loader = {
        timeout = 1;
        limine = {
          enable = true;
          extraConfig = ''
            quiet: yes
          '';
        };
      };
      plymouth.enable = true;
    };
    users.users.greeter = {
      extraGroups = [
        "video"
        "input"
        "render"
      ];
    };
  };
}
