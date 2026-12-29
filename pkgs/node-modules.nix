# The npm packages projects can use without a registry.
{
  stdenv,
  nodejs,
  pnpm,
  fetchPnpmDeps,
  pnpmConfigHook,
}:
let
  # The release-age rule applies when the lockfile is resolved; checking it again needs the registry.
  env.pnpm_config_minimum_release_age = "0";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "sandbox-node-modules";
  version = "1";
  src = ./node-modules;

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    inherit env;
    fetcherVersion = 4;
    hash = "sha256-rkWwfz4N5rYgpFLRzVe4ETyTAXFTu2pyzKiGSTaWRqQ=";
  };

  nativeBuildInputs = [
    nodejs
    pnpm
    pnpmConfigHook
  ];

  inherit env;

  # pnpm's state files record times and build paths.
  installPhase = ''
    rm -f node_modules/.modules.yaml node_modules/.pnpm-workspace-state*.json
    mkdir -p $out/lib
    cp -a node_modules $out/lib/
  '';
  dontStrip = true;
})
