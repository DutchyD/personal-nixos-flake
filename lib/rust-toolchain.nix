# Single source of truth for the Rust toolchain, shared by the home profile and Rust dev shells.
{ pkgs }:

pkgs.rust-bin.stable.latest.default.override {
  extensions = [
    "rust-analyzer"
    "rust-src"
  ];
}
