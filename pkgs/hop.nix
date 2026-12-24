{
  lib,
  buildGoModule,
  fetchFromGitHub,
}:
buildGoModule {
  pname = "hop";
  version = "0.1.0";

  # No official Nix packaging upstream. Pinned to the v0.1.0 tag.
  src = fetchFromGitHub {
    owner = "UnfamousThomas";
    repo = "hop";
    rev = "v0.1.0";
    hash = "sha256-QLx6fPA6ozr6cPy9+kJc4SpRXtVpIEgqtH+g1dadX5Q=";
  };

  vendorHash = "sha256-bLRoQ4t/9WXdiEv+9XX9FaHiheMk+9aheIEawkBWi3o=";

  subPackages = [ "cmd/hop" ];

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    $out/bin/hop --help >/dev/null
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
