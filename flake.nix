{
  description = "ENS nano, a software for designing DNA nanostructures.";

  # Nixpkgs / NixOS version to use.
  inputs.nixpkgs.url = "nixpkgs/nixos-25.05";

  outputs =
    { self, nixpkgs }:
    let

      lib = nixpkgs.lib;

      # to work with older version of flakes
      lastModifiedDate = self.lastModifiedDate or self.lastModified or "19700101";

      # Helper function to generate an attrset '{ x86_64-linux = f "x86_64-linux"; ... }'.
      forAllSystems = lib.genAttrs lib.systems.flakeExposed;

    in

    {

      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };

        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              self.packages.${system}."0.6.0"
              # Vulkan graphics drivers stuff
              mesa
              vulkan-tools
            ];

            # Forcefully add vulkan-loader to the env vars
            shellHook = ''
                export LD_LIBRARY_PATH="$(nix build --no-link --print-out-paths nixpkgs#vulkan-loader)/lib:$LD_LIBRARY_PATH"
            '';
            
            # Force X11 to be used since it is not supported by the software
            WAYLAND_DISPLAY = "";
          };
        }
      );

      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
          # All released versions of ENS nano

          versionsAttr = {
            # version -> hash
            "0.6.0" = {
              "ensnano" = "sha256-WIc05IFZ7nU87bGJrjXEUnbst5VL1GZqIaXbSfta664=";
              gitDeps = {
                "chebyshev_polynomials-0.1.0" = "sha256-1jhX3hF9XiM1u8hwdl1pNKLoeAIxVj8t78uvMfbUHek=";
                "confy-0.4.0" = "sha256-Yk/vkjqYWxyB6QzQXT059cnG89RcsQN9vb/kv/g/fM4=";
                "iced_aw-0.2.0" = "sha256-/55kZe4RWr51ewYiaELUDPZ5kYrRMZgCFhP7NFBqsLc=";
                "lyon-0.15.6" = "sha256-ob5S3ypWJ5zrifetPWPbYLIEbS0Lw+F7tw4jrgpIDBk=";
                "ultraviolet-0.8.0-alpha.0" = "sha256-naCu0P6xxr4mggwegJdj+HR8z5sl2JqTs0jR3AR4ibg=";
              };
            };
            # TODO: add remaining versions
          };

          # Helper function to generate an attrset '{ "1.1" = f "1.1" "sha256-..."; ... }'.
          forAllVersions =
            f:
            lib.listToAttrs (
              lib.map (ver: lib.nameValuePair ver (f ver versionsAttr."${ver}")) (lib.attrNames versionsAttr)
            );

          packages = forAllVersions (
            version: hashAttr:
              pkgs.callPackage ./package.nix { version = version; hashAttr = hashAttr; }
          );
        in
        packages
        // {
          default = packages."${lib.last (lib.naturalSort (lib.attrNames versionsAttr))}";
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-rfc-style);
    };
}

