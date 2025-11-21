{
  description = "Zig development environment with latest master build";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        
        # Fetch the latest Zig master build
        zigMaster = pkgs.stdenv.mkDerivation rec {
          pname = "zig"; # https://ziglang.org/builds/zig-x86_64-linux-0.16.0-dev.747+493ad58ff.tar.xz
          arch_amd = "x86_64";
          arch_arm = "aarch64";
          os_linux = "linux";
          os_mac = "macos";

          version = "0.16.0-dev.747+493ad58ff";

          src = pkgs.fetchurl {
            url = 
              if pkgs.stdenv.isLinux && pkgs.stdenv.isx86_64 then
                "https://ziglang.org/builds/zig-${arch_amd}-${os_linux}-${version}.tar.xz"
              else if pkgs.stdenv.isDarwin && pkgs.stdenv.isx86_64 then
                "https://ziglang.org/builds/zig-${arch_amd}-${os_mac}-${version}.tar.xz"
              else if pkgs.stdenv.isDarwin && pkgs.stdenv.isAarch64 then
                "https://ziglang.org/builds/zig-${arch_amd}-${os_mac}-${version}.tar.xz"
              else if pkgs.stdenv.isLinux && pkgs.stdenv.isAarch64 then
                "https://ziglang.org/builds/zig-${arch_arm}-${os_linux}-${version}.tar.xz"
              else
                throw "Unsupported platform";
            hash = "sha256-FKSsoZEBWpkIJ9PA4R3Q09hbdTUnE53x3Ac2B17sxb8="; 
          };

          dontConfigure = true;
          dontBuild = true;

          installPhase = ''
            mkdir -p $out
            cp -r * $out/
            mkdir -p $out/bin
            ln -s $out/zig $out/bin/zig
          '';

          meta = with pkgs.lib; {
            description = "Zig programming language (master branch)";
            homepage = "https://ziglang.org/";
            license = licenses.mit;
            platforms = platforms.unix;
          };
        };
      in
      {
        packages.default = zigMaster;
        
        devShells.default = pkgs.mkShell {
          buildInputs = [
            zigMaster
          ];

          shellHook = ''
            echo "Zig development environment (master build)"
            echo "Zig version: $(zig version)"
          '';
        };
      }
    );
}
