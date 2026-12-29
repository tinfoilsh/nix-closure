# The package set the pack carries. Grouped by what an agent reaches for, so a
# reviewer can see what a group buys before deciding whether it earns its bytes.
{ pkgs, nixpkgs }:

let
  inherit (pkgs) lib;
  inherit (lib) lowPrio;

  # Exported by the profile script rather than baked in: buildEnv produces a
  # tree, not an environment, so the shell has to be told where these live.
  profile = pkgs.writeTextFile {
    name = "sandbox-profile";
    destination = "/etc/profile.d/50-sandbox.sh";
    text = ''
      export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
      export NIX_SSL_CERT_FILE="$SSL_CERT_FILE"
      export LOCALE_ARCHIVE=${pkgs.glibcLocales}/lib/locale/locale-archive
      export TZDIR=${pkgs.tzdata}/share/zoneinfo
      export LANG=C.UTF-8
      export FONTCONFIG_FILE=${pkgs.sandbox-desktop.fontconfig}
      export NLTK_DATA=${nltkData}
      export SANDBOX_NODE_MODULES=${pkgs.sandbox-node-modules}/lib/node_modules
      export NODE_PATH="$SANDBOX_NODE_MODULES"
      export SANDBOX_CARGO_CONFIG=${cargoConfig}
      export SANDBOX_GOPROXY=${goProxy}
      export SANDBOX_GO_MOD=${./pkgs/go-modules}
      export PLAYWRIGHT_BROWSERS_PATH=${pkgs.playwright-driver.browsers}
      export PRISMA_SCHEMA_ENGINE_BINARY=${pkgs.prisma-engines}/bin/schema-engine
      export JAVA_HOME_17=${pkgs.jdk17}
      export JAVA_HOME_21=${pkgs.jdk21}
      export JAVA_HOME_25=${pkgs.jdk25}

      case $- in
        *i*)
          if [ -z "''${_SANDBOX_SHELL_INITIALIZED:-}" ]; then
            if [ -n "''${BASH_VERSION:-}" ]; then
              . ${pkgs.bash-completion}/share/bash-completion/bash_completion
              eval "$(${pkgs.carapace}/bin/carapace _carapace bash)"
              eval "$(${pkgs.zoxide}/bin/zoxide init bash)"
              case ":$SHELLOPTS:" in
                *:emacs:*|*:vi:*) eval "$(${pkgs.atuin}/bin/atuin init bash)" ;;
              esac
              eval "$(${pkgs.starship}/bin/starship init bash)"
              _SANDBOX_SHELL_INITIALIZED=1
            elif [ -n "''${ZSH_VERSION:-}" ]; then
              autoload -Uz compinit && compinit
              eval "$(${pkgs.carapace}/bin/carapace _carapace zsh)"
              eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"
              eval "$(${pkgs.atuin}/bin/atuin init zsh)"
              eval "$(${pkgs.starship}/bin/starship init zsh)"
              _SANDBOX_SHELL_INITIALIZED=1
            fi
          fi
          ;;
      esac
    '';
  };

  # Pins `nixpkgs` to the tree this pack was built from, so `nix run nixpkgs#x`
  # and `nix-shell -p x` evaluate to paths the pack already holds.
  registry = pkgs.writeTextFile {
    name = "sandbox-registry";
    destination = "/etc/nix/registry.json";
    text = builtins.toJSON {
      version = 2;
      flakes = [
        {
          from = {
            type = "indirect";
            id = "nixpkgs";
          };
          to = {
            type = "path";
            path = "${nixpkgs}";
          };
        }
      ];
    };
  };

  pythonLibraries =
    p:
    with p;
    [
      numpy
      pandas
      polars
      pyarrow
      matplotlib
      scipy
      scikit-learn
      requests
      httpx
      beautifulsoup4
      lxml
      pyyaml
      pillow
      openpyxl
      python-docx
      pypdf
      ipython
      pytest
      rich
      # office and PDF
      python-pptx
      xlsxwriter
      xlrd
      pyxlsb
      odfpy
      msoffcrypto-tool
      olefile
      oletools
      mammoth
      markitdown
      pypandoc
      pyexcel
      formulas
      tablib
      reportlab
      fpdf2
      pdfplumber
      pymupdf
      pikepdf
      pdfminer-six
      pdf2image
      pytesseract
      camelot
      tabula-py
      docx2txt
      weasyprint
      extract-msg
      mail-parser
      python-oxmsg
      unstructured
      docling
      deep-translator
      argostranslate
      # notebooks, charts, apps
      manim
      manim-slides
      manimpango
      (manimgl.overridePythonAttrs {
        postPatch = ''
          substituteInPlace manimlib/__init__.py \
            --replace-fail "import pkg_resources" "import importlib.metadata" \
            --replace-fail "pkg_resources.get_distribution" "importlib.metadata.distribution"
        '';
      })
      jupyter
      jupyterlab
      notebook
      jupyter-book
      jupytext
      papermill
      nbconvert
      ipywidgets
      ipympl
      marimo
      seaborn
      plotly
      kaleido
      altair
      bokeh
      plotnine
      holoviews
      hvplot
      panel
      pygal
      great-tables
      wordcloud
      squarify
      mplfinance
      adjusttext
      streamlit
      dash
      # data, statistics, machine learning
      duckdb
      adbc-driver-manager
      sqlalchemy
      sqlmodel
      ibis-framework
      pyreadstat
      rpy2
      dask
      xarray
      zarr
      tables
      h5py
      netcdf4
      fastparquet
      petl
      pandera
      statsmodels
      sympy
      networkx
      igraph
      xgboost
      lightgbm
      catboost
      shap
      optuna
      mlflow
      pymc
      arviz
      bambi
      numpyro
      pyro-ppl
      emcee
      lifelines
      scikit-survival
      prophet
      pingouin
      arch
      tsfresh
      umap-learn
      hdbscan
      rapidfuzz
      jellyfish
      numba
      cython
      cvxpy
      pulp
      ortools
      pyomo
      casadi
      nlopt
      simpy
      control
      gymnasium
      # AI
      torch
      torchvision
      torchaudio
      transformers
      sentence-transformers
      datasets
      tiktoken
      accelerate
      peft
      trl
      diffusers
      timm
      ultralytics
      onnxruntime
      tensorflow
      keras
      jax
      flax
      spacy
      nltk
      gensim
      llama-cpp-python
      faiss
      chromadb
      lancedb
      sqlite-vec
      hnswlib
      langchain
      llama-index
      openai
      anthropic
      p.mcp
      litellm
      instructor
      dspy
      outlines
      guidance
      # images, audio, video
      opencv4
      scikit-image
      imageio
      rembg
      pillow-heif
      rawpy
      exifread
      imagehash
      face-recognition
      easyocr
      moviepy
      av
      librosa
      soundfile
      pydub
      mido
      mutagen
      noisereduce
      scenedetect
      faster-whisper
      openai-whisper
      kokoro
      speechrecognition
      pyttsx3
      # drawing, 3D, games, GUI
      pycairo
      cairosvg
      svgwrite
      drawsvg
      svgpathtools
      fonttools
      diagrams
      schemdraw
      graphviz
      pyx
      trimesh
      numpy-stl
      pyvista
      vtk
      ezdxf
      pygame
      pyglet
      moderngl
      pyopengl
      pyqt6
      pyside6
      tkinter
      kivy
      textual
      # maps and science
      geopandas
      shapely
      fiona
      pyogrio
      rasterio
      pyproj
      cartopy
      folium
      osmnx
      geopy
      h3
      gpxpy
      biopython
      rdkit
      astropy
      scanpy
      anndata
      pysam
      mne
      nibabel
      pydicom
      simpleitk
      (itk.overrideAttrs (o: {
        # SWIG 4.5 no longer provides the Python 2 integer functions.
        postPatch = o.postPatch + ''
          grep -rl PyInt_ Modules/Bridge/NumPy/include Wrapping/Generators/Python/PyBase |
            xargs sed -i 's/\bPyInt_/PyLong_/g'
        '';
      }))
      monai
      nilearn
      ase
      openmm
      pyscf
      obspy
      skyfield
      ephem
      cirq
      qiskit
      qutip
      # web, security, hardware
      fastapi
      uvicorn
      flask
      django
      playwright
      selenium
      scrapy
      trafilatura
      html2text
      markdownify
      feedparser
      icalendar
      vobject
      ics
      python-magic
      py7zr
      dateparser
      pycountry
      holidays
      phonenumbers
      faker
      qrcode
      pyzbar
      cryptography
      scapy
      pwntools
      capstone
      pefile
      lief
      pyserial
      pyusb
    ]
    # The transformer models need a spacy-curated-transformers older than the pinned one.
    ++ lib.attrValues (
      lib.filterAttrs (n: v: lib.isDerivation v && !lib.hasSuffix "_trf" n) spacy-models
    )
    # Their tests, or the version they report, disagree with the pinned dependencies.
    ++
      map
        (
          pkg:
          pkg.overridePythonAttrs {
            doCheck = false;
            dontCheckPythonMetadata = true;
          }
        )
        [
          datashader
          smolagents
        ];
  # mlflow and mlflow-skinny, among others, ship the same files.
  python = (pkgs.python313.withPackages pythonLibraries).override { ignoreCollisions = true; };
  rLibraries = with pkgs.rPackages; [
    tidyverse
    ggplot2
    data_table
    lme4
    survival
    shiny
    rmarkdown
    knitr
    quarto
    forecast
    caret
    randomForest
    brms
    rstan
    DESeq2
    Seurat
    haven
    readxl
    openxlsx
    plotly
    devtools
  ];
  rEnv = pkgs.rWrapper.override { packages = rLibraries; };
  # Typst, NLTK and editor extensions fetch these on demand, so they ship in the pack.
  typstWithPackages = pkgs.typst.withPackages (
    p:
    lib.filter lib.isDerivation (
      lib.attrValues (lib.filterAttrs (name: _: builtins.match ".*_[0-9]+_[0-9]+_[0-9]+" name == null) p)
    )
  );
  nltkData = pkgs.symlinkJoin {
    name = "sandbox-nltk-data";
    paths = lib.filter lib.isDerivation (lib.attrValues pkgs.nltk-data);
  };
  haskellWithLibraries = pkgs.haskellPackages.ghcWithHoogle (
    p: with p; [
      aeson
      aeson-pretty
      algebraic-graphs
      ansi-terminal
      arithmoi
      async
      attoparsec
      base16-bytestring
      base64-bytestring
      bifunctors
      blaze-html
      brick
      cassava
      cereal
      Chart
      Chart-diagrams
      clock
      cmark-gfm
      colour
      comonad
      conduit
      conduit-extra
      criterion
      crypton
      data-default
      data-fix
      diagrams
      diagrams-svg
      distributive
      dlist
      either
      extra
      fgl
      fingertree
      foldl
      formatting
      free
      fsnotify
      generic-lens
      gloss
      hashable
      hashtables
      heaps
      hedgehog
      hedis
      hmatrix
      hspec
      http-api-data
      http-client
      http-client-tls
      http-conduit
      http-types
      HUnit
      JuicyPixels
      lens
      lens-aeson
      lifted-base
      linear
      logict
      lucid
      massiv
      math-functions
      megaparsec
      microlens
      monad-control
      monad-logger
      mono-traversable
      mutable-containers
      mwc-random
      network
      network-uri
      optics
      optparse-applicative
      pandoc
      pandoc-types
      parallel
      persistent
      persistent-sqlite
      pipes
      polysemy
      postgresql-simple
      pretty-simple
      prettyprinter
      primitive
      profunctors
      psqueues
      QuickCheck
      raw-strings-qq
      random
      recursion-schemes
      regex-tdfa
      req
      resourcet
      retry
      safe
      safe-exceptions
      scientific
      scotty
      sdl2
      semigroupoids
      servant
      servant-client
      servant-server
      shake
      shakespeare
      singletons
      split
      sqlite-simple
      statistics
      streaming
      streamly
      tagged
      tasty
      tasty-hunit
      tasty-quickcheck
      text-icu
      these
      tls
      turtle
      typed-process
      unliftio
      unordered-containers
      utf8-string
      uuid
      vector
      vector-algorithms
      vty
      wai
      wai-extra
      warp
      websockets
      wreq
      xml-conduit
      yaml
      yesod
      zip-archive
      zlib
      effectful
      kan-extensions
      indexed-traversable
      witherable
      selective
      monad-par
      sbv
      what4
      blaze-svg
      reanimate
      integer-logarithms
    ]
  );
  juliaWithLibraries = pkgs.julia_112.withPackages [
    "DataFrames"
    "CSV"
    "JSON"
    "JSON3"
    "YAML"
    "Arrow"
    "XLSX"
    "SQLite"
    "DuckDB"
    "HTTP"
    "Plots"
    "CairoMakie"
    "StatsBase"
    "StatsPlots"
    "Distributions"
    "GLM"
    "HypothesisTests"
    "MLJ"
    "Flux"
    "Zygote"
    "ForwardDiff"
    "Optim"
    "JuMP"
    "HiGHS"
    "DifferentialEquations"
    "Symbolics"
    "Unitful"
    "QuadGK"
    "Interpolations"
    "FFTW"
    "DSP"
    "SpecialFunctions"
    "Roots"
    "Polynomials"
    "StaticArrays"
    "CategoricalArrays"
    "DataStructures"
    "Graphs"
    "Images"
    "FileIO"
    "Pluto"
    "Revise"
    "IJulia"
    "BenchmarkTools"
    "ProgressMeter"
  ];
  rubyWithLibraries = pkgs.ruby.withPackages (
    p: with p; [
      activerecord
      activesupport
      bigdecimal
      csv
      dotenv
      faraday
      jekyll
      jwt
      kramdown
      mini_magick
      minitest
      mysql2
      nokogiri
      pg
      pry
      puma
      rack
      rails
      rake
      redis
      rmagick
      rouge
      rspec
      rubocop
      sequel
      sinatra
      sqlite3
      thor
      webrick
    ]
  );
  perlWithLibraries = pkgs.perl.withPackages (
    p: with p; [
      BioPerl
      DateTime
      DBDPg
      DBDSQLite
      DBI
      ExcelWriterXLSX
      GD
      HTMLParser
      ImageExifTool
      JSON
      JSONXS
      LWP
      Mojolicious
      Moo
      Moose
      PathTiny
      PDL
      SpreadsheetParseExcel
      TestMost
      TextCSV
      TryTiny
      XMLLibXML
      YAML
    ]
  );
  luaWithLibraries = pkgs.lua5_4.withPackages (
    p: with p; [
      argparse
      busted
      http
      inspect
      lpeg
      lsqlite3
      lua-cjson
      lua-term
      luafilesystem
      luasec
      luasocket
      luautf8
      lyaml
      penlight
    ]
  );
  # Cargo and Go read these only when pointed at them, so they can still reach their registries.
  cargoConfig = pkgs.writeText "sandbox-cargo.toml" ''
    [source.crates-io]
    replace-with = "sandbox"

    [source.sandbox]
    directory = "${pkgs.rustPlatform.importCargoLock { lockFile = ./pkgs/rust-crates/Cargo.lock; }}"
  '';
  goProxy =
    (pkgs.buildGoModule {
      pname = "sandbox-go-modules";
      version = "1";
      src = ./pkgs/go-modules;
      proxyVendor = true;
      vendorHash = "sha256-t+wMvD5+8v5X1oUiZtO4RfbHwdQPlVQA779Rz3qXtB4=";
    }).goModules;
  editorExtensions = with pkgs.vscode-extensions; [
    charliermarsh.ruff
    dbaeumer.vscode-eslint
    esbenp.prettier-vscode
    golang.go
    james-yu.latex-workshop
    jnoortheen.nix-ide
    llvm-vs-code-extensions.vscode-clangd
    ms-python.python
    ms-toolsai.jupyter
    myriad-dreamin.tinymist
    redhat.java
    redhat.vscode-yaml
    reditorsupport.r
    rust-lang.rust-analyzer
    tamasfe.even-better-toml
  ];
  postgres = pkgs.postgresql.withPackages (p: [
    p.pgvector
    p.postgis
  ]);
  dotnet = pkgs.dotnetCorePackages.combinePackages [
    pkgs.dotnet-sdk_10
    pkgs.dotnet-sdk_8
  ];

  runtimeAliases =
    pkgs.runCommand "sandbox-runtime-aliases" { nativeBuildInputs = [ pkgs.makeWrapper ]; }
      ''
        mkdir -p $out/bin
        ln -s ${pkgs.nodejs_22}/bin/node $out/bin/node22
        makeWrapper ${pkgs.nodejs_22}/bin/npm $out/bin/npm22 --prefix PATH : ${pkgs.nodejs_22}/bin
        makeWrapper ${pkgs.nodejs_22}/bin/npx $out/bin/npx22 --prefix PATH : ${pkgs.nodejs_22}/bin
        ln -s ${pkgs.nodejs_24}/bin/node $out/bin/node24
        makeWrapper ${pkgs.nodejs_24}/bin/npm $out/bin/npm24 --prefix PATH : ${pkgs.nodejs_24}/bin
        makeWrapper ${pkgs.nodejs_24}/bin/npx $out/bin/npx24 --prefix PATH : ${pkgs.nodejs_24}/bin
        ln -s ${pkgs.yarn-berry}/bin/yarn $out/bin/yarn-berry
        ln -s ${pkgs.goose}/bin/goose $out/bin/goose-migrate
      '';

  languageAlternatives = map lowPrio (
    with pkgs;
    [
      python311
      python312
      python314
      pypy3
      nodejs_22
      nodejs_24
      yarn-berry
      jdk17
      jdk25
      gfortran
      goose
    ]
  );

  languages = with pkgs; [
    beamPackages.elixir
    bun
    deno
    dotnet
    go
    gradle
    jdk21
    kotlin
    luaWithLibraries
    maven
    nodejs
    perlWithLibraries
    php
    phpPackages.composer
    pnpm
    python
    rubyWithLibraries
    typescript
    uv
    yarn
    zig
    groovy
    beamPackages.erlang
    rebar3
    gleam
    haskellWithLibraries
    cabal-install
    stack
    ocaml
    dune_3
    opam
    racket
    scala-cli
    sbt
    clojure
    leiningen
    babashka
    nim
    crystal
    odin
    swift
    sbcl
    juliaWithLibraries
    rEnv
    octaveFull
    dart
    luajit
    luarocks
    solc
    foundry
    wasmtime
    wasmer
    wabt
    binaryen
    emscripten
  ];

  # cargo/rustc/rust-analyzer come from nixpkgs so they are in the closure;
  # rustup is demoted because its shims shadow them and resolve nothing until
  # it has downloaded a toolchain, which the enclave has no network for.
  rust = [
    pkgs.cargo
    pkgs.clippy
    pkgs.rust-analyzer
    pkgs.rustc
    pkgs.rustfmt
    (lowPrio pkgs.rustup)
    pkgs.cargo-nextest
    pkgs.cargo-watch
    pkgs.bacon
    pkgs.cargo-expand
    pkgs.cargo-machete
    pkgs.cargo-llvm-cov
    pkgs.cargo-flamegraph
    pkgs.cargo-insta
    pkgs.cargo-hack
    pkgs.cargo-semver-checks
    pkgs.cargo-zigbuild
    pkgs.cargo-bloat
    pkgs.cargo-show-asm
    pkgs.sqlx-cli
    pkgs.diesel-cli
    pkgs.wasm-pack
    pkgs.trunk
  ];

  # clang is demoted so gcc owns cc/c++/cpp; clang-tools carries clangd and
  # clang-format, which is why neither appears again under servers/formatters.
  # stdenv has no bin/; it is here because `nix-shell -p` realises it.
  native = [
    pkgs.autoconf
    pkgs.automake
    pkgs.binutils
    pkgs.clang-tools
    pkgs.cmake
    pkgs.gcc
    pkgs.gnumake
    pkgs.libtool
    pkgs.llvm
    pkgs.meson
    pkgs.ninja
    pkgs.pkg-config
    pkgs.protobuf
    pkgs.stdenv
    (lowPrio pkgs.clang)
    pkgs.mold
    pkgs.lld
    pkgs.ccache
    pkgs.sccache
    pkgs.bazel_7
    pkgs.go-task
    pkgs.scons
    pkgs.bear
    pkgs.cppcheck
    pkgs.include-what-you-use
    pkgs.nasm
    pkgs.bison
    pkgs.flex
    pkgs.doxygen
    pkgs.gersemi
  ];

  agents = with pkgs; [
    amp-cli
    antigravity-cli
    claude-code
    codex
    crush
    cursor-cli
    droid
    github-copilot-cli
    goose-cli
    hermes-agent
    openclaw
    opencode
    pi-coding-agent
    qwen-code
  ];

  servers = with pkgs; [
    basedpyright
    bash-language-server
    dockerfile-language-server
    elixir-ls
    gopls
    jdt-language-server
    kotlin-language-server
    lua-language-server
    marksman
    nixd
    phpactor
    ruby-lsp
    sqls
    svelte-language-server
    tailwindcss-language-server
    taplo
    terraform-ls
    typescript-language-server
    vscode-langservers-extracted
    vue-language-server
    yaml-language-server
    zls
    csharp-ls
    tinymist
    fsautocomplete
    haskell-language-server
    ocamlPackages.ocaml-lsp
    metals
    clojure-lsp
    astro-language-server
    emmet-language-server
    prisma-language-server
    vtsls
    helm-ls
    docker-compose-language-service
    protols
    starpls
    neocmakelsp
    mesonlsp
    texlab
    typos-lsp
    harper
    perlnavigator
    fish-lsp
    just-lsp
    postgres-language-server
  ];

  checkers = with pkgs; [
    actionlint
    biome
    buf
    cargo-audit
    cargo-deny
    codespell
    deadnix
    eslint
    gitleaks
    golangci-lint
    hadolint
    kubeconform
    markdownlint-cli2
    mypy
    osv-scanner
    rubocop
    ruff
    semgrep
    shellcheck
    sqlfluff
    statix
    tflint
    trivy
    typos
    yamllint
    phpstan
    clj-kondo
    ktlint
    detekt
    checkstyle
    squawk
    shellharden
    bats
    vale
    lychee
    editorconfig-checker
    reuse
    zizmor
    checkov
    conftest
    open-policy-agent
    regal
    kube-linter
  ];

  formatters = with pkgs; [
    gofumpt
    google-java-format
    ktfmt
    nixfmt
    prettier
    shfmt
    stylua
    csharpier
    phpPackages.php-cs-fixer
    ormolu
    fourmolu
    ocamlformat
    cljfmt
    scalafmt
    swift-format
    pgformatter
    sql-formatter
    sqruff
    yamlfmt
    html-tidy
    djlint
    bazel-buildtools
  ];

  dataAndText = with pkgs; [
    dasel
    duckdb
    exiftool
    ffmpeg-full
    fx
    ghostscript
    graphviz
    gron
    hexyl
    htmlq
    imagemagick
    jless
    jo
    jq
    libxml2
    mermaid-cli
    miller
    pandoc
    poppler-utils
    qpdf
    qsv
    sqlite
    sqlite-utils
    tesseract
    typstWithPackages
    xmlstarlet
    yq-go
  ];

  # The desktop supplies Chromium and Firefox; mermaid-cli also uses Chromium.
  networkAndWeb = with pkgs; [
    aria2
    cloudflared
    croc
    curl
    dnsutils
    grpcurl
    hurl
    iproute2
    iputils
    mitmproxy
    mkcert
    mtr
    netbird
    netcat-gnu
    ngrok
    nmap
    openssh
    openssl
    rclone
    rsync
    socat
    step-cli
    # Mesh VPNs and tunnels reach peers only through plain tcp or udp connections the owner allows.
    tailscale
    tcpdump
    # A bunker joins a Teleport cluster as a node through the Perimeter's teleport connection.
    teleport
    traceroute
    websocat
    wget
    xh
    zerotierone
    oha
    k6
    vegeta
    wrk
    ghz
    doggo
    gping
    trippy
    iperf3
    wireshark
  ];

  # Backend code an agent cannot run is code it cannot verify.
  # garage rather than minio for S3: nixpkgs marks minio insecure since
  # upstream abandoned it, and unauthenticated object write does not belong in
  # a pack whose hash is attested.
  services = with pkgs; [
    caddy
    etcd
    garage_2
    mailpit
    mariadb
    nats-server
    nginx
    postgres
    valkey
    memcached
    rabbitmq-server
    apacheKafka
    mosquitto
    opensearch
    meilisearch
    typesense
    qdrant
    clickhouse
    influxdb2
    neo4j
    surrealdb
    ferretdb
    prometheus
    opentelemetry-collector
    keycloak
    haproxy
    envoy
    traefik
    pgbouncer
    mongodb-ce
  ];

  debugAndProfile = with pkgs; [
    bpftrace
    delve
    gdb
    htop
    hyperfine
    lldb
    lsof
    ltrace
    perf
    py-spy
    rr
    samply
    strace
    valgrind
    heaptrack
    bcc
    uftrace
    elfutils
    kcov
    lcov
    gcovr
    bloaty
    inferno
    rizin
    binwalk
    checksec
    diffoscope
  ];

  # moreutils is demoted so GNU parallel owns `parallel`.
  shell = [
    pkgs.age
    pkgs.ast-grep
    pkgs.bashInteractive
    pkgs.bat
    pkgs.bc
    pkgs.bzip2
    pkgs.coreutils
    pkgs.delta
    pkgs.difftastic
    pkgs.diffutils
    pkgs.direnv
    pkgs.entr
    pkgs.expect
    pkgs.fd
    pkgs.file
    pkgs.findutils
    pkgs.fzf
    pkgs.gawk
    pkgs.gh
    pkgs.git
    pkgs.git-lfs
    pkgs.gnugrep
    pkgs.gnupg
    pkgs.gnused
    pkgs.gnutar
    pkgs.gzip
    pkgs.jujutsu
    pkgs.just
    pkgs.less
    pkgs.ncdu
    pkgs.nix-output-monitor
    pkgs.nix-tree
    pkgs.nurl
    pkgs.p7zip
    pkgs.parallel
    pkgs.patch
    pkgs.pre-commit
    pkgs.procps
    pkgs.psmisc
    pkgs.pv
    pkgs.ripgrep
    pkgs.sd
    pkgs.sops
    pkgs.time
    pkgs.tmux
    pkgs.tokei
    pkgs.tree
    pkgs.unzip
    pkgs.util-linux
    pkgs.vim
    pkgs.watchexec
    pkgs.which
    pkgs.xz
    pkgs.zip
    pkgs.zstd
    (lowPrio pkgs.moreutils)
    pkgs.ncurses
    pkgs.gettext
    pkgs.inetutils
    pkgs.nettools
    pkgs.whois
    pkgs.rename
    pkgs.dos2unix
    pkgs.lz4
    pkgs.brotli
    pkgs.cpio
    pkgs.cabextract
    pkgs.dpkg
    pkgs.rpm
    pkgs.inotify-tools
    pkgs.sysstat
    pkgs.patchelf
    pkgs.zsh
    pkgs.fish
    pkgs.nushell
    pkgs.bash-completion
    pkgs.neovim
    pkgs.helix
    pkgs.nano
    pkgs.micro
    pkgs.kakoune
    pkgs.emacs-nox
    pkgs.zellij
  ];

  # Locales, certs and zoneinfo have no bin/, but the profile script above is
  # dead without them. man-db is here because man-pages needs a reader.
  runtime = with pkgs; [
    cacert
    glibc
    glibcLocales
    linuxHeaders
    man-db
    man-pages
    man-pages-posix
    profile
    registry
    sandbox-desktop
    tzdata
  ];

  cloud = with pkgs; [
    awscli2
    azure-cli
    cosign
    crane
    dive
    doctl
    flyctl
    google-cloud-sdk
    k9s
    kubectl
    kubernetes-helm
    opentofu
    oras
    skopeo
    syft
    wrangler
    pulumi-bin
    ansible
    kubectx
    stern
    helmfile
    kubeseal
    argocd
    fluxcd
    eksctl
    istioctl
    cilium-cli
    hcloud
    oci-cli
    linode-cli
    scaleway-cli
    s5cmd
    regclient
    azure-storage-azcopy
    supabase-cli
    stripe-cli
    netlify-cli
    firebase-tools
    railway
    heroku
    turso-cli
    pscale
    natscli
    kcat
    redpanda-client
    temporal-cli
    atlas
    dbmate
    terraform
    packer
    vault
    consul
    nomad
  ];
  mcp = with pkgs; [
    github-mcp-server
    playwright-mcp
    mcp-nixos
    mcp-grafana
    mcp-proxy
  ];
  humanTools = with pkgs; [
    eza
    zoxide
    starship
    atuin
    carapace
    lazygit
    gitui
    gitu
    tig
    lazyjj
    jjui
    serie
    yazi
    broot
    glow
    moor
    erdtree
    bottom
    btop
    procs
    viddy
    hwatch
    dust
    duf
    dysk
    lnav
    tailspin
    hl-log-viewer
    csvlens
    tabiew
    visidata
    jnv
    posting
    scooter
    serpl
  ];
  searchAndProcess = with pkgs; [
    ripgrep-all
    choose
    grex
    jaq
    xan
    csvkit
    yj
    jc
    cue
    go-jsonnet
    pkl
    ouch
    xcp
    rip2
    fclones
    kondo
    pueue
    mprocs
    process-compose
    universal-ctags
    tree-sitter
    global
    cscope
  ];
  gitAndForges = with pkgs; [
    mergiraf
    git-absorb
    git-branchless
    git-cliff
    git-filter-repo
    git-sizer
    glab
    tea
    hut
    mercurial
    subversion
    prek
    lefthook
  ];
  goTools = with pkgs; [
    gotools
    go-tools
    govulncheck
    gotestsum
    air
    templ
    sqlc
    mockgen
    golines
    goreleaser
    ko
    oapi-codegen
    protoc-gen-go
    protoc-gen-go-grpc
    protoc-gen-connect-go
  ];
  pythonTools = with pkgs; [
    ty
    pyrefly
    poetry
    pdm
    hatch
    pipx
    bandit
    pip-audit
    memray
  ];
  javascriptTools = with pkgs; [
    oxlint
    dprint
    stylelint
    prisma-engines
    playwright-driver.browsers
    chromedriver
    geckodriver
  ];
  security = with pkgs; [
    trufflehog
    grype
    ssh-audit
    testssl
    sslscan
    minisign
    rage
    jwt-cli
    openbao
    cfssl
    slsa-verifier
    _1password-cli
    codeql
  ];
  databaseClients = with pkgs; [
    usql
    pgcli
    litecli
    mycli
    harlequin
    lazysql
    rainfrog
  ];
  docsAndMedia = with pkgs; [
    d2
    plantuml
    mdbook
    zola
    hugo
    asciidoctor
    texliveFull
    librsvg
    oxipng
    pngquant
    jpegoptim
    libwebp
    libavif
    vips
    gifsicle
    gifski
    sox
    ocrmypdf
    mupdf
    python3Packages.weasyprint
    libreoffice-stable
    vhs
    charm-freeze
    asciinema
    asciinema-agg
    gum
    yt-dlp
  ];
  quartoWithLibraries = pkgs.quarto.override {
    # Quarto would build its own copy of this environment, without ignoreCollisions.
    python3.withPackages = _: python;
    extraRPackages = rLibraries;
  };
  documentTools = with pkgs; [
    quartoWithLibraries
    calibre
    pdfarranger
    pdftk
    xournalpp
    diff-pdf
    diffpdf
    pdfposter
    pdfcpu
    pdf2svg
    pdfgrep
    k2pdfopt
    scribus
    zettlr
    joplin-desktop
    obsidian
    djvulibre
    antiword
    catdoc
    odt2txt
    unrtf
    mdbtools
    libpst
    readstat
    xpdf
    enscript
    wkhtmltopdf
    onlyoffice-desktopeditors
    presenterm
    marp-cli
    reveal-md
    tectonic
    typstyle
    img2pdf
    unpaper
    scantailor-advanced
    gImageReader
    ocrfeeder
    cuneiform
    jbig2enc
    paperwork
  ];
  writingTools = with pkgs; [
    (aspellWithDicts (d: [ d.en ]))
    (hunspell.withDicts (d: [ d.en_US-large ]))
    languagetool
    wordnet
    dict
    sdcv
    libretranslate
    anki
  ];
  artTools = with pkgs; [
    gimp
    inkscape
    krita
    darktable
    rawtherapee
    digikam
    libraw
    libheif
    libjxl
    potrace
    vtracer
    realesrgan-ncnn-vulkan
    upscayl
    rembg
    hugin
    enblend-enfuse
    pinta
    mypaint
    lazpaint
    libresprite
    aseprite
    blockbench
    synfigstudio
    pencil2d
    glaxnimate
    rnote
    openboard
    gmic
    mat2
    fontforge
    gcolor3
    figlet
    chafa
    qrencode
    zbar
  ];
  mediaTools = with pkgs; [
    kdePackages.kdenlive
    shotcut
    handbrake
    vlc
    mpv
    mkvtoolnix
    mediainfo
    auto-editor
    ffsubsync
    audacity
    tenacity
    ardour
    sonic-visualiser
    whisper-cpp
    openai-whisper
    piper-tts
    espeak-ng
    flac
    lame
    opus-tools
    lilypond
    frescobaldi
    musescore
    abcm2ps
    fluidsynth
    soundfont-fluid
    timidity
    lmms
    hydrogen
    surge-xt
    guitarix
    yoshimi
    zynaddsubfx
    calf
    lsp-plugins
    mixxx
    vmpk
    aubio
    rubberband
    supercollider
    sonic-pi
    chuck
    csound
    puredata
    faust
  ];
  scienceTools = with pkgs; [
    asymptote
    gnuplot
    veusz
    labplot
    drawio
    pikchr
    svgbob
    ditaa
    structurizr-cli
    sage
    maxima
    wxmaxima
    pari
    gap
    giac
    yacas
    singular
    macaulay2
    polymake
    scilab-bin
    z3
    cvc5
    lean4
    coq
    isabelle
    agda
    tlaplus
    dafny
    why3
    fstar
    glpk
    scip
    highs
    cbc
    ipopt
    minizinc
    clingo
    swi-prolog
    souffle
    gretl
    pspp
    jasp-desktop
    geogebra6
    root
    paraview
    elmerfem
    gmsh
    stellarium
    snakemake
    nextflow
    samtools
    bcftools
    bwa
    minimap2
    blast
    muscle
    fastqc
    igv
    bedtools
    openbabel
    avogadro2
    pymol
    gromacs
    lammps
  ];
  engineeringTools = with pkgs; [
    blender
    freecad
    openscad
    solvespace
    meshlab
    f3d
    povray
    openvdb
    openrocket
    prusa-slicer
    orca-slicer
    candle
    librecad
    qcad
    kicad
    librepcb
    horizon-eda
    fritzing
    ngspice
    qucs-s
    simulide
    logisim-evolution
    digital
    verilator
    iverilog
    ghdl
    nvc
    yosys
    nextpnr
    gtkwave
    arduino-cli
    platformio
    gcc-arm-embedded
    pkgsCross.avr.buildPackages.gcc
    avrdude
    esptool
    picotool
    openocd
    dfu-util
    minicom
    picocom
    sigrok-cli
    pulseview
    gnuradio
    gqrx
    qemu
    qgis
    gdal
    proj
    josm
    osmium-tool
    tippecanoe
    gpsbabel
    viking
    gpxsee
    openorienteering-mapper
  ];
  gameTools = with pkgs; [
    godot_4
    godot_4-export-templates-bin
    love
    raylib
    SDL2
    sfml
    glfw
    bullet
    ogre
    assimp
    mesa-demos
    vulkan-tools
    renderdoc
    glslang
    shaderc
    stockfish
    gnuchess
    katago
    frotz
    inform7
    dosbox-staging
    scummvm
    retroarch
    mame
    mgba
    wineWow64Packages.stable
    winetricks
    nethack
    crawl
    wesnoth
    supertux
    supertuxkart
    openttd
  ];
  # gnat, chicken, gambit, mono and tinycc share command names with the main compilers and ghostscript.
  extraLanguages =
    with pkgs;
    map lowPrio [
      chicken
      gambit
      gnat
      mono
      musl
      tinycc
    ]
    ++ [
      dmd
      ldc
      vlang
      fpc
      lazarus
      gprbuild
      gnucobol
      fasm
      yasm
      gforth
      pharo
      gnu-smalltalk
      guile
      mitscheme
      mlton
      smlnj
      factor-lang
      picat
      mercury
      haxe
      idris2
      purescript
      hare
      janet
      rakudo
      tcl
      tk
      io
      sdcc
      cc65
      flutter
      android-tools
      android-studio
    ];
  moneyTools = with pkgs; [
    ledger
    hledger
    beancount
    fava
    gnucash
    kmymoney
    ta-lib
    quantlib
  ];
  recoveryTools = with pkgs; [
    testdisk
    ddrescue
    sleuthkit
    volatility3
    john
    hashcat
    yara
    clamav
    ghidra
    radare2
    imhex
    ghex
    veracrypt
    keepassxc
    cryptsetup
    libguestfs
    squashfsTools
    cdrtools
    xorriso
    innoextract
    msitools
    unrar
    unar
    _7zz
    borgbackup
    restic
    par2cmdline
    czkawka
    jdupes
    rmlint
  ];
  referenceTools = with pkgs; [
    (lowPrio tldr)
    kiwix
    kiwix-tools
    zeal
    tealdeer
    cheat
    navi
    python3.doc
    llama-cpp
    ollama
    docling
    tika
  ];
  desktopApps = with pkgs; [
    (vscode-with-extensions.override { vscodeExtensions = editorExtensions; })
    (vscode-with-extensions.override {
      vscode = vscodium;
      vscodeExtensions = editorExtensions;
    })
    zed-editor
    sublime4
    evince
    kdePackages.okular
    zathura
    sioyek
    qpdfview
    foliate
    mcomix
    ristretto
    file-roller
    kdePackages.ark
    peazip
    fsearch
    galculator
    gnumeric
    abiword
    dbeaver-bin
    sqlitebrowser
    meld
    thunderbird
  ];
in
lib.concatLists [
  documentTools
  writingTools
  artTools
  mediaTools
  scienceTools
  engineeringTools
  gameTools
  extraLanguages
  moneyTools
  recoveryTools
  referenceTools
  desktopApps
  docsAndMedia
  databaseClients
  security
  javascriptTools
  pythonTools
  goTools
  gitAndForges
  searchAndProcess
  humanTools
  mcp
  agents
  checkers
  cloud
  dataAndText
  debugAndProfile
  formatters
  languages
  languageAlternatives
  [ runtimeAliases ]
  native
  networkAndWeb
  runtime
  rust
  servers
  services
  shell
]
