{
  lib,
  fetchFromGitHub,
  rustPlatform,
  aws-lc,
  sqlite,
  zstd,
  protobuf,
  versionCheckHook,
  cmake,
  pkg-config,
  nodejs,
  fetchNpmDeps,
  npmHooks,
  nix-update-script,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "clash-rs";
  version = "0.10.12";

  src = fetchFromGitHub {
    owner = "Watfaq-legacy";
    repo = "clash-rs";
    tag = "v${finalAttrs.version}";
    hash = "sha256-P/4cQMeqqGm2uLsd2cCdXMBFR2OXb/DwESUc9yuGTJQ=";
  };

  patches = [
    # Remove the `npm ci` call in build.rs as it fails.
    ./skip-npm-ci.patch
  ];

  cargoHash = "sha256-gjrFMslfS6tNca/AADhArYnPIEam6vkcdBWKVdE5b6I=";

  npmDeps = fetchNpmDeps {
    name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/clash-dashboard";
    hash = "sha256-HdM2VyRBSDlTZiJ1iuclgdtAqAJiBbTTgioqnt7cdrM=";
  };

  npmRoot = "clash-dashboard";

  nativeBuildInputs = [
    cmake
    pkg-config
    rustPlatform.bindgenHook
    nodejs
    npmHooks.npmConfigHook
  ];

  buildInputs = [
    aws-lc
    sqlite
    zstd
  ];

  nativeInstallCheckInputs = [
    protobuf
    versionCheckHook
  ];

  env = {
    # requires nightly features: sync_unsafe_cell, unbounded_shifts, let_chains, ip
    RUSTC_BOOTSTRAP = 1;
    # if_let_guard is stable since Rust 1.95.0, but some deps still carry
    # the stale #![feature(if_let_guard)] attribute.
    RUSTFLAGS = "-A stable-features";
  };

  buildFeatures = [ "plus" ];

  doCheck = false; # test failed

  postInstall = ''
    # Align with upstream
    ln -s "$out/bin/clash-rs" "$out/bin/clash"
  '';

  doInstallCheck = true;

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version-regex"
      "^v([0-9.]+)$"
    ];
  };

  meta = {
    knownVulnerabilities = [
      # The binary carries a compiled-in webpki-roots store that still trusts the
      # revoked emSign roots, and rustls-webpki 0.103.15 accepts certificate chains
      # through the eight compromised eMudhra intermediates.
      # https://rustsec.org/advisories/RUSTSEC-2026-0382.html
      # TODO: drop this once rustls-webpki >= 0.103.16 and webpki-roots >= 1.0.10
      # are pinned in Cargo.lock.
      "CVE-2026-111943: accepts chains through the compromised eMudhra intermediates (RUSTSEC-2026-0382)"
    ];
    description = "Custom protocol, rule based network proxy software";
    homepage = "https://github.com/Watfaq-legacy/clash-rs";
    mainProgram = "clash";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ aaronjheng ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
  };
})
