{
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    mkOption
    mkEnableOption
    mkMerge
    types
    concatStringsSep
    optionalString
    optionals
    ;
  cfg = config.custom.wireguard;
  localhostIps = [
    "192.168.0.0/16"
    "169.254.0.0/16"
    "172.16.42.0/24"
  ];
in
{
  options.custom.wireguard = {
    enable = mkEnableOption "custom wireguard config to be used as a VPN client";
    killswitch = mkEnableOption "wireguard killswitch to prevent leaks";
    localhost = mkEnableOption "allow localhost access for ips ${localhostIps}";
    ips = mkOption {
      description = "The IP addr of the interface";
      type = types.listOf types.str;
      default = null;
    };
    privateKeyFile = mkOption {
      description = "Path to wg private key";
      type = types.str;
      default = null;
    };
    peers = mkOption {
      description = "wg peers name, public key, allowed ips";
      type = types.listOf types.attrs;
      default = [ ];
    };
  };
  config = mkIf cfg.enable (mkMerge [
    (mkIf cfg.killswitch {
      networking = {
        nftables = {
          enable = true;
          ruleset = ''
            table inet killswitch {
              chain output {
                type filter hook output priority 0; policy drop;
                iifname "lo" accept
                oifname "lo" accept
                oifname "wg0" accept
                meta mark 0x1b39 accept
                ct state established,related accept
                ${optionalString cfg.localhost "ip daddr { ${concatStringsSep ", " localhostIps} } accept"}
              }
            }
          '';
        };
      };
    })
    (mkIf cfg.enable {
      networking = {
        wireguard = {
          enable = true;
          useNetworkd = true;
          interfaces.wg0 = {
            table = "1000";
            fwMark = "0x1b39";
            inherit (cfg) ips;
            inherit (cfg) privateKeyFile;
            inherit (cfg) peers;
          };
        };
      };
      systemd.network.networks."40-wg0".routingPolicyRules =
        (optionals cfg.localhost (
          map (To: {
            inherit To;
            Table = "main";
            Priority = 5;
          }) localhostIps
        ))
        ++ [
          {
            FirewallMark = 6969;
            InvertRule = true;
            Table = 1000;
            Priority = 10;
          }
          {
            SuppressPrefixLength = 0;
            Table = "main";
            Priority = 20;
          }
        ];
    })
  ]);
}
