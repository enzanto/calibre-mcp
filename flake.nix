{
  description = "Calibre MCP Server - Model Context Protocol server for Calibre library";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages.default = pkgs.buildGoModule {
          pname = "calibre-mcp";
          version = "1.1.0";
          src = ./.;

          # Vendor hash for go modules
          vendorHash = "sha256-Y1RI21b45kBzZsVXZQsIbXrKRzpEatB1I1lvmttmHFo=";

          buildInputs = [ pkgs.sqlite ];
          nativeBuildInputs = [ pkgs.pkg-config ];

          # Only build the main binary
          subPackages = [ "cmd/calibre-mcp" ];

          # Enable CGO for SQLite
          env.CGO_ENABLED = "1";

          meta = with pkgs.lib; {
            description = "MCP server for accessing Calibre book library";
            longDescription = ''
              An MCP (Model Context Protocol) server that provides access to a local Calibre library.
              Supports searching books, retrieving book details, and accessing EPUB content.
            '';
            homepage = "https://github.com/benoute/calibre-mcp";
            maintainers = [ ];
            mainProgram = "calibre-mcp";
          };
        };

        # Development shell with all necessary tools
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            go
            sqlite
            pkg-config
            gcc
            gopls
            gotools
            go-tools
          ];

          shellHook = ''
            echo "Calibre MCP development environment"
            echo "Go version: $(go version)"
            export CGO_ENABLED=1
          '';
        };

        # Convenience outputs
        apps.default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/calibre-mcp";
        };
      }
    );
}
