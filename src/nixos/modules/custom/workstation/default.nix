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
    ;
  cfg = config.custom.workstation;
in
{
  options.custom.workstation = {
    enable = mkEnableOption "the shared developer baseline";
  };

  config = mkIf cfg.enable {
    nix = {
      settings = {
        substituters = [
          "https://nix-community.cachix.org"
          "https://cache.nixos.org/"
        ];
        trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        ];
      };
    };

    security.sudo-rs.enable = true;

    environment = {
      systemPackages = with pkgs; [
        ffmpeg
        gcc
      ];
      wordlist.enable = true;
      variables = {
        SUDO_ASKPASS = "${pkgs.askpass}/bin/askpass";
        NIX_SUDOOPTS = "-A";
      };
    };

    fonts = {
      fontDir.enable = true;
      packages = with pkgs; [
        nerd-fonts.fira-code
        nerd-fonts.symbols-only
        noto-fonts
        noto-fonts-color-emoji
        noto-fonts-lgc-plus
        emacs-all-the-icons-fonts
        inter
      ];
    };

    programs = {
      git.enable = true;
      zoxide.enable = true;
      zsh.enable = true;
      nix-ld.enable = true;
      ladybird.enable = true;
      nix-ld.libraries = with pkgs; [
        alsa-lib
        at-spi2-atk
        cairo
        cups
        dbus
        expat
        glib
        gtk3
        libgbm
        libx11
        libxcb
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxkbcommon
        libxrandr
        libxrender
        libxtst
        libxi
        freetype
        vulkan-loader
        libGL
        nspr
        nss
        pango
      ];
    };

    services = {
      pipewire.enable = true;
      dbus.enable = true;
      locate.enable = true;
      guix.enable = true;
      libretranslate.enable = mkIf cfg.workstation true;
      transmission.enable = true;
    };
  };
}
