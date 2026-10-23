{
  fetchFromGitHub,
  rustPlatform,
  lib,
  ipset,
}:

rustPlatform.buildRustPackage {
  pname = "trojan-rs";
  version = "0.16.0-unstable-2024-11-21";

  src = fetchFromGitHub {
    owner = "lazytiger";
    repo = "trojan-rs";
    rev = "a996b83e3d57b571fa59f01034fcdd32a09ee8bc";
    hash = "sha256-rtYvsFxxhkUuR/tLrRFvRBLG8C84Qs0kYmXkNP/Ai3c=";
  };

  cargoHash = "sha256-1HrIjkv/CyHCiC3RzQ2M8kHl74eMsWNfypr8PsL6kA0=";

  nativeBuildInputs = [ rustPlatform.bindgenHook ];
  buildInputs = [ ipset ];

  env = {
    RUSTC_BOOTSTRAP = true;
    RUSTFLAGS = "--cfg tokio_unstable";
  };

  meta = {
    knownVulnerabilities = [
      # rustls-webpki 0.102.8 accepts certificate chains through the eight
      # compromised eMudhra intermediates, and webpki-roots 0.26.6 still trusts the
      # revoked emSign roots. The 0.102 branch is end of life and has no patched
      # release; the fix is an upstream move to rustls 0.23 / rustls-webpki 0.103.16.
      # https://rustsec.org/advisories/RUSTSEC-2026-0382.html
      "CVE-2026-111943: accepts chains through the compromised eMudhra intermediates (RUSTSEC-2026-0382)"
    ];
    homepage = "https://github.com/lazytiger/trojan-rs";
    description = "Trojan server and proxy programs written in Rust";
    license = lib.licenses.mit;
    mainProgram = "trojan";
    maintainers = with lib.maintainers; [ oluceps ];
  };
}
