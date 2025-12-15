{
  description = "Rust WASM build deps";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay.url = "github:oxalica/rust-overlay";
    flake-utils.url = "github:numtide/flake-utils";

    cargo-leptos-src.url = "github:leptos-rs/cargo-leptos/main";
  };

  outputs = {
    nixpkgs,
    rust-overlay,
    flake-utils,
    cargo-leptos-src,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        overlays = [(import rust-overlay)];

        pkgs = import nixpkgs {
          inherit system overlays;
        };

        my-cargo-leptos = pkgs.rustPlatform.buildRustPackage {
          pname = "cargo-leptos";
          version = "0.3.1";
          src = cargo-leptos-src;
          cargoHash = "sha256-WlzkTZHWDkE2rhH+fi8+aa/mkjBEVwQK8cTxd2JUuZ8=";
          doCheck = false;
          nativeBuildInputs = [
            pkgs.perl
          ];
        };
      in
        with pkgs; {
          devShells.default = mkShell {
            buildInputs = [
              # Rust
              (rust-bin.nightly.latest.default.override {
                targets = ["x86_64-unknown-linux-gnu" "wasm32-unknown-unknown"];
                extensions = ["rust-src"];
              })

              # Leptos
              my-cargo-leptos
              wasm-bindgen-cli
            ];
          };
        }
    );
}
