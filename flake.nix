{
  description = "Nix closures packed as modelwrap artifacts";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixgl = {
      url = "github:nix-community/nixGL";
      flake = false;
    };
    hermes-agent.url = "github:NousResearch/hermes-agent";
  };

  outputs =
    {
      nixpkgs,
      nixgl,
      hermes-agent,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          hermes-agent.overlays.default
          (final: prev: {
            # Avro 1.12 hits GCC 16's speculative-devirtualization array-bounds warning.
            avro-cpp = prev.avro-cpp.override { stdenv = final.gcc15Stdenv; };
            # glibc 2.44's C23 declarations must precede TinyCThread's compatibility macros.
            libserdes = prev.libserdes.overrideAttrs (old: {
              # Avro 1.12's public headers assume fmt's header-only mode.
              env.CPPFLAGS = "-DFMT_HEADER_ONLY";
              postPatch = old.postPatch + ''
                substituteInPlace src/tinycthread.h --replace-fail '#include <time.h>' \
                  '#include <time.h>
                #include <stdlib.h>
                #undef ONCE_FLAG_INIT'
              '';
            });
            # GHC 9.12 ships time and Cabal-syntax newer than hadolint's dependencies allow.
            haskellPackages = prev.haskellPackages.extend (
              _: hprev: {
                language-docker = final.haskell.lib.doJailbreak hprev.language-docker;
                spdx = final.haskell.lib.doJailbreak hprev.spdx;
              }
            );
            # Pkg.build fails on weak dependencies that nixpkgs' minimal Julia registry cannot name.
            julia_112 = prev.julia_112 // {
              withPackages =
                final.callPackage
                  (final.applyPatches {
                    name = "julia-modules";
                    src = "${final.path}/pkgs/development/julia-modules";
                    patches = [ ./pkgs/julia-weak-deps.patch ];
                  })
                  {
                    julia = prev.julia_112;
                    # ZeroMQ_jll links libsodium.so.23, which libsodium_jll 1.0.22 no longer ships.
                    augmentedRegistry = final.applyPatches {
                      name = "julia-registry";
                      src = final.callPackage "${final.path}/pkgs/development/julia-modules/registry.nix" { };
                      postPatch = ''
                        sed -i '/^\["1.0.22+0"\]$/a yanked = true' jll/L/libsodium_jll/Versions.toml
                      '';
                    };
                  };
            };
            # Isabelle's cvc5 1.2.0 predates CMake 4.5.
            isabelle = prev.isabelle.override {
              cvc5 = final.cvc5.overrideAttrs (old: {
                patches = old.patches or [ ] ++ [
                  (final.fetchpatch {
                    url = "https://github.com/cvc5/cvc5/commit/afabed488b81710676fa81df408989d550779988.patch";
                    hash = "sha256-uNq9sUD/46RtprCRby1UqRQwHXNJNR1wc0uTSiE5yDQ=";
                  })
                ];
              });
            };
            # SWIG 4.5 no longer provides Python 2 compatibility macros.
            mypaint = prev.mypaint.overrideAttrs (old: {
              postPatch = old.postPatch or "" + ''
                substituteInPlace lib/tiledsurface.hpp --replace-fail PyString_FromString PyUnicode_FromString
              '';
            });
            mycli = prev.mycli.overridePythonAttrs (old: {
              pythonRelaxDeps = old.pythonRelaxDeps ++ [ "pycryptodomex" ];
            });
            # surrealdb vendors a prefixed jemalloc, which nixpkgs' cargo hook would swap for the system one.
            surrealdb = prev.surrealdb.overrideAttrs { dontCargoUseSystemLibs = true; };
            droid = final.callPackage ./pkgs/droid.nix { };
            envoy = final.callPackage ./pkgs/envoy.nix { };
            qdrant = final.callPackage ./pkgs/qdrant.nix { };
            sandbox-node-modules = final.callPackage ./pkgs/node-modules.nix { };
            selkies = final.callPackage ./pkgs/selkies.nix { };
            nixgl = import nixgl {
              pkgs = final;
              enable32bits = false;
              enableIntelX86Extensions = false;
            };
            sandbox-desktop = import ./desktop.nix { pkgs = final; };
          })
        ];
        config.allowUnfree = true;
        # Checkov only verifies signatures; CVE-2024-23342 affects signing and key generation.
        # openclaw is flagged for prompt injection with full system access, which the sandbox contains.
        config.permittedInsecurePackages = [
          "python3.14-ecdsa-0.19.2"
          "openclaw-2026.10.5"
        ];
      };
    in
    {
      packages.${system} = {
        # nix is in here because the CVM mounts this pack as the lower layer of
        # a local-overlay store, which Lix does not implement.
        closure = pkgs.buildEnv {
          name = "sandbox-toolchain";
          # A set this wide collides on shared names (cc, parallel, ...).
          # toolchain.nix demotes the loser of every collision that matters;
          # this only keeps the long tail from failing the build.
          ignoreCollisions = true;
          paths = [ pkgs.nix ] ++ import ./toolchain.nix { inherit pkgs nixpkgs; };
        };

        # Pinned: the packer must be the nix the closure carries.
        inherit (pkgs) nix sqlite selkies;
        desktop = pkgs.sandbox-desktop;
      };
    };
}
