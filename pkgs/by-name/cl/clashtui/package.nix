{
  lib,
  fetchFromGitHub,
  rustPlatform,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clashtui";
  version = "0.3.1";

  src = fetchFromGitHub {
    owner = "JohanChane";
    repo = "clashtui";
    tag = "v${finalAttrs.version}";
    hash = "sha256-roP252d0lO7eN2KCHiuPPI5o8QqtPWJvmeex8sAmKww=";
  };

  cargoHash = "sha256-7y31iZoSJ98XDiC+Akahgfp/lI5haaek6UpFtaCtGW8=";

  cargoBuildFlags = [ "--all-features" ];

  checkFlags = [
    # need fhs
    "--skip=utils::config::test::test_save_and_load"
  ];

  doInstallCheck = true;

  nativeInstallCheckInputs = [
    versionCheckHook
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    knownVulnerabilities = [
      # minreq pulls in rustls 0.21 and rustls-webpki 0.101.7, which accepts
      # certificate chains through the eight compromised eMudhra intermediates.
      # The 0.101 branch is end of life and has no patched release, and the
      # compiled-in webpki-roots 0.25.4 store still trusts the revoked emSign
      # roots. The fix is an upstream move to rustls 0.23 / rustls-webpki 0.103.16.
      # https://rustsec.org/advisories/RUSTSEC-2026-0382.html
      "CVE-2026-111943: accepts chains through the compromised eMudhra intermediates (RUSTSEC-2026-0382)"
    ];
    description = "Mihomo (Clash.Meta) TUI Client";
    homepage = "https://github.com/JohanChane/clashtui";
    changelog = "https://github.com/JohanChane/clashtui/releases/tag/v${finalAttrs.version}";
    mainProgram = "clashtui";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ VZstless ];
  };
})
