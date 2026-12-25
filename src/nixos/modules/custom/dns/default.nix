{
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkIf
    mkMerge
    mkEnableOption
    mkOption
    concatMapStringsSep
    types
    ;
  cfg = config.custom.dns;

  egressRules = ''
    table inet filter {
      chain output {
        type filter hook output priority 0; policy accept;

        meta oifname "lo" accept

        # Allow dns only to the configured resolvers
    ${concatMapStringsSep "\n" (server: ''
      ip daddr ${server} udp dport 53 accept
      ip daddr ${server} tcp dport 53 accept'') cfg.servers}

        # Block DNS to anywhere else
        udp dport 53 drop
        tcp dport 53 drop
        tcp dport 853 drop
      }
    }
  '';
in
{
  options.custom.dns = {
    servers = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = ''
        The DNS servers to use.
      '';
    };
    dnscrypt.enable = mkEnableOption "dnscrypt-proxy";
    unbound.enable = mkEnableOption "unbound";
    unbound.listen = mkOption {
      type = types.listOf types.str;
      default = [ "127.0.0.1" ];
      description = ''
        The interfaces to listen on.
      '';
    };
    unbound.allow = mkOption {
      type = types.listOf types.str;
      default = [ "127.0.0.1/32" ];
      description = ''
        The interfaces to allow queries from.
      '';
    };

    killswitch.enable = mkEnableOption "drop outgoing DNS that does not target custom.dns.servers";
  };

  config = mkIf (cfg.servers != [ ]) (mkMerge [
    {
      services.resolved.enable = false;
      networking = {
        nameservers = cfg.servers;
        resolvconf.enable = true;
      };
    }
    (mkIf cfg.unbound.enable {
      services.unbound = {
        enable = true;
        settings = {
          server = {
            do-not-query-localhost = "no";
            interface = cfg.unbound.listen;
            access-control = map (s: "${s} allow") cfg.unbound.allow;
          };
        };
      };
    })
    (mkIf cfg.dnscrypt.enable {
      services =
        let
          dnscryptPort = if cfg.unbound.enable then "5353" else "53";
        in
        {
          dnscrypt-proxy = {
            enable = true;
            settings = {
              listen_addresses = [ "127.0.0.1:${dnscryptPort}" ];
            };
          };
          unbound.settings = {
            forward-zone = [
              {
                name = ".";
                forward-addr = [ "127.0.0.1@${dnscryptPort}" ];
              }
            ];
          };
        };
    })
    (mkIf cfg.killswitch.enable {
      networking.nftables = {
        enable = true;
        ruleset = lib.mkDefault egressRules;
      };
    })
  ]);
}
