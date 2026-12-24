{
  flake.modules.homeManager.ssh = {
    # The default IdentityAgent (1Password's socket) is set in
    # onepassword.nix, since it depends on that feature being enabled.
    # ssh offers whatever keys the agent holds. github.com is pinned to the
    # agenix-decrypted key in mirror-repos.nix when secrets/mirror-ssh.age exists.
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;

      # Personal server, root login, aliased to "ai" so plain ssh/scp/rsync
      # take it too (`scp mc root@ai:/usr/local/bin/mc`), not just hop.
      # ecdsa key, so 1Password's agent above can't hold it (ed25519/RSA
      # only): IdentitiesOnly keeps ssh from trying the agent's keys against
      # it first and getting rejected.
      settings."ai" = {
        HostName = "46.225.156.102";
        User = "root";
        IdentityFile = "~/.ssh/id_ecdsa";
        IdentitiesOnly = true;
      };
    };
  };
}
