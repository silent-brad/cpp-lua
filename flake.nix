{
  description = "C++/Lua Dev Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let pkgs = import nixpkgs { inherit system; };
      in {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "c++-lua-dev-env";
          version = "0.0.1";
          src = ./.;

          buildInputs = with pkgs; [ gcc cmake ];

          buildPhase = ''
            ${pkgs.cmake}/bin/cmake build .
            make
          '';

          installPhase = ''
            mkdir -p $out/bin
            cp ./cpp-lua $out/bin/
          '';
        };

        devShells.default =
          pkgs.mkShell { packages = with pkgs; [ gcc cmake ]; };
      });
}
