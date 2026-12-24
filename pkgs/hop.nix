{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule {
  pname = "hop";
  version = "0.2.0";

  # No official Nix packaging upstream. Pinned to the v0.2.0 tag.
  src = fetchFromGitHub {
    owner = "UnfamousThomas";
    repo = "hop";
    rev = "v0.2.0";
    hash = "sha256-QAUAKk7Q03Jii1Sltkeq3h9l+U8+WLcOCs830aXRiIo=";
  };

  vendorHash = "sha256-bLRoQ4t/9WXdiEv+9XX9FaHiheMk+9aheIEawkBWi3o=";

  # hop-ssh is the first-party ssh plugin (modules/features/terminal/cli-tools.nix
  # symlinks it into ~/.config/hop/plugins). It's a `main` package under
  # plugins/, not a separate Go module, so it builds alongside cmd/hop.
  subPackages = [
    "cmd/hop"
    "plugins/hop-ssh"
  ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/hop --help >/dev/null
    $out/bin/hop-ssh info >/dev/null
    runHook postInstallCheck
  '';

  meta = {
    description = "Jump to kubectl contexts, ssh hosts and more by typing a few words";
    homepage = "https://github.com/UnfamousThomas/hop";
    # Upstream has no LICENSE file.
    license = lib.licenses.unfree;
    platforms = lib.platforms.unix;
    mainProgram = "hop";
  };
}
