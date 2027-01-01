{
  description = "Edward Hesketh's homepage";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs, ... }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSystem = nixpkgs.lib.genAttrs supportedSystems;
      pkgsForSystem = system: import nixpkgs { inherit system; };
    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = pkgsForSystem system;
          zas = pkgs.buildGoModule (
            let
              version = "e7afcf0f80d9d9ef1f13a802486161e1734f7c5d";
            in
            {
              pname = "zas";
              inherit version;
              src = pkgs.fetchFromGitHub {
                owner = "darccio";
                repo = "zas";
                rev = version;
                hash = "sha256-6EtuNVagFlS6R9kW0RRnfEJYxowrEdj/WsgpUoG1ApE=";
              };
              vendorHash = "sha256-RBXc3yqjyuSAn0ts8kjoqjLTV6JB9SnU13HGkJ5tp8U=";
            }
          );
        in
        rec {
          edwardh-dev = pkgs.stdenv.mkDerivation {
            name = "edwardh-dev";
            src = pkgs.lib.cleanSource ./.;
            buildInputs = [
              zas
              pkgs.minify
            ];
            buildPhase = ''
              zas
              minify -rs .zas/deploy/ -o minified
            '';
            installPhase = ''
              mkdir -p $out
              cp -r minified/. $out
            '';
          };
          default = edwardh-dev;
        }
      );
      devShells = forEachSystem (
        system:
        let
          pkgs = pkgsForSystem system;
        in
        {
          default = pkgs.mkShell {
            inputsFrom = [
              self.packages.${system}.pico-edbus
            ];
          };
        }
      );
    };
}
