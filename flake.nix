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
            # Extract and build Lua
            tar -xzf ${pkgs.lua5_4.src}
            cd lua-5.4.7
            make generic
            cd ..

            # Build the project with pre-built Lua
            ${pkgs.cmake}/bin/cmake -DLUA_INCLUDE_DIR=$PWD/lua-5.4.7/src -DLUA_LIBRARIES=$PWD/lua-5.4.7/src/liblua.a .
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
