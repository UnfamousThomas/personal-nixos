{ config, inputs, ... }:
let
  inherit (config.flake.modules) homeManager;
in
{
  # Work apps. Slack is a plain nixpkgs package; Granola is built from the
  # pinned macOS release (pkgs/granola.nix) since it has no Linux build.
  flake.modules.nixos.work =
    { config, ... }:
    {
      home-manager.users.${config.my.user}.imports = [ homeManager.work ];

      # fleet-infra's root CA -- trusts every cert the fleet issues.
      # Re-export from fleet-infra/falloria-root-ca.crt if it rotates.
      security.pki.certificateFiles = [ ../../../assets/falloria-root-ca.crt ];

      # Flox sends usage metrics by default; this is its documented
      # system-wide switch (flox-config(1)).
      environment.etc."flox.toml".text = ''
        disable_metrics = true
      '';
    };

  flake.modules.homeManager.work =
    { lib, pkgs, ... }:
    let
      # JVM tools (Gradle, etc.) keep their own cacerts and never consult
      # security.pki above, so repos whose flox env pulls a JDK (falloria-network,
      # mono-services) can't resolve Artifact Keeper without this. Built from a
      # real JDK's cacerts (well-known roots, correct keystore format) plus our
      # one extra entry, rather than mutating the flox-provided JDK's store,
      # which lives in the read-only Nix store. Re-export the cert from
      # fleet-infra/falloria-root-ca.crt if it rotates (see assets/, above).
      falloriaJavaTrustStore = pkgs.runCommand "falloria-java-cacerts" { nativeBuildInputs = [ pkgs.jdk ]; } ''
        cp ${pkgs.jdk}/lib/openjdk/lib/security/cacerts $out
        chmod u+w $out
        keytool -importcert -noprompt -trustcacerts \
          -alias falloria-root-ca \
          -file ${../../../assets/falloria-root-ca.crt} \
          -keystore $out \
          -storepass changeit
      '';
    in
    {
      # devbase's team global tools (Flox `global` environment: Claude Code,
      # jq, ...) in every zsh. Published with devbase's environments/global.toml.
      # Runs last, so anything earlier in .zshrc is already set up.
      programs.zsh.initContent = lib.mkAfter ''
        eval "$(flox activate -r thomas-palts/global -m run)"
      '';

      home.sessionVariables.JDK_JAVA_OPTIONS = "-Djavax.net.ssl.trustStore=${falloriaJavaTrustStore} -Djavax.net.ssl.trustStorePassword=changeit";

      home.packages = [
        pkgs.slack
        pkgs.granola
        # Flox isn't in nixpkgs: from its own flake (input in flake.nix, cache in
        # core/nix-settings.nix).
        inputs.flox.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
