{config, ...}: {
  # KNOT_MASTER_KEY=<base64>;
  # KNOT_ADMIN_SECRET=<base16>;
  age.secrets."knot-env".file = ../secrets/knot-env.age;

  # Frontend is tangled.org: register knot.plue.space under Settings → Knots there.
  # HTTP (127.0.0.1:5555) is exposed through caddy on :443.
  services.tangled.knot-rs = {
    enable = true;
    environmentFile = config.age.secrets."knot-env".path;
    settings = {
      server = {
        hostname = "knot.plue.space";
        admins = [
          "did:plc:usucbdwz7frtkxjzxqtdtulu"
        ];
        # git over ssh on the standard port; the system sshd lives on 2200
        ssh_listen_addr = "[::]:22";
      };
      atproto.plc_directory = "https://plc.directory";
      contact.email = "admin@plue.space";
      # enables `knot-server admin ...` (members, invites, bans); value lives in knot-env.age
      acl.legacy_admin_secret_env = "KNOT_ADMIN_SECRET";
      xrpc = {
        trusted_proxy_header = "x-forwarded-for";
        trusted_proxies = ["127.0.0.1" "::1"];
      };
      # tangled.org's mirrors back code/file search; unlisted indexers get 403 on registerNotify
      sync.indexers =
        map (did: {
          inherit did;
          lxm = ["org.tangled.git.uploadPack" "com.atproto.sync.getRepo"];
        }) [
          "did:web:mirror.tangled.network"
          "did:web:mirror.next.tangled.org"
        ];
    };
  };

  # knot.plue.space is DNS-only (not tunnelled) so git over ssh on :22 works without cloudflared.
  services.caddy = {
    enable = true;
    virtualHosts."knot.plue.space".extraConfig = "reverse_proxy 127.0.0.1:5555";
  };

  # residential IP may change; keep the knot.plue.space A record pointing at it
  age.secrets."cloudflare-dns-token".file = ../secrets/cloudflare-dns-token.age;
  services.cloudflare-dyndns = {
    enable = true;
    apiTokenFile = config.age.secrets."cloudflare-dns-token".path;
    domains = ["knot.plue.space"];
    proxied = false;
    ipv6 = false;
  };

  networking.firewall.allowedTCPPorts = [22 80 443];
  networking.firewall.allowedUDPPorts = [22];
}
