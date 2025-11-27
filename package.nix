{
  lib,
  pkgs,
  version, # string
  hashAttr,# { "ensnano" = hash; gitDeps = { gitRustCrate = hash } }
}:
  pkgs.rustPackages.rustPlatform.buildRustPackage {
    name = "ensnano";
    version = "${version}";

    src = ./.;

    # src = pkgs.fetchFromGitHub {
    #   owner = "ensnano";
    #   repo = "ensnano";
    #   tag = "${version}";
    #   sha256 = hashAttr."ensnano";
    # };

    # TODO: no cargo lock file is in the repo...
    cargoLock = {
    # cargoDeps = pkgs.rustPlatform.importCargoLock {
      lockFile = ./Cargo.lock;
      outputHashes = hashAttr.gitDeps;
    };

    nativeBuildInputs = with pkgs; [
      pkg-config
    ];

    buildInputs = with pkgs; [
      gtk3.dev
      # gtk3-x11.dev
      vulkan-tools
      # mesa # TODO: might be needed?
    ];

    # patchPhase = ''
    #   export LD_LIBRARY_PATH="${pkgs.vulkan-tools}/lib:$LD_LIBRARY_PATH"
    # '';

    meta = with lib; {
      description = "ENS nano, a software for designing DNA nanostructures.";
      homepage = "https://www.ens-lyon.fr/ensnano/";
      licenses = with licenses; [
        gpl3Only
      ];
      maintainers = [];
      # platforms = []; # TODO: not sure how to fill it in
    };
  }


