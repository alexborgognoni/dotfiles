_final: prev: {
  opencode = prev.callPackage ./opencode/package.nix { };

  # Keep nixpkgs' Claude wrapper and runtime dependencies; replace only the
  # data from downloads.claude.ai/claude-code-releases/2.1.351/manifest.zst.json.
  claude-code = prev.claude-code.override {
    manifest = {
      version = "2.1.351";
      platforms =
        builtins.mapAttrs
          (_: checksum: {
            binary = "claude.zst";
            inherit checksum;
          })
          {
            linux-x64 = "bd7fa666e497eee61ba934dba1135d0b625cd65eb668d77c81707cd910d41ed8";
            linux-arm64 = "152da5e7090517c7c63e65116597fa5f60b4f7f51a02a2372c9725b19e8af753";
            darwin-arm64 = "b13c2a56cafaaa49e341729f5590af1389614e0c08c974a73f07093b3afda39b";
          };
    };
  };
}
