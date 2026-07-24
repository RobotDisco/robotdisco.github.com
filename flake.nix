{
  description = "Gaelan's home page";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      pkgsFor = (
        system:
        import nixpkgs {
          inherit system;
          config.permittedInsecurePackages = [ "pnpm-9.15.9" ];
        }
      );
      forAllSystems = lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
        in
        {
          default = pkgs.mkShell {
            nativeBuildInputs = with pkgs; [
              just
              just-formatter
              just-lsp

              nixd
              nixfmt

              stylelint
              stylelint-lsp
              vscode-langservers-extracted
            ];
          };
        }
      );

      formatter = forAllSystems (system: (pkgsFor system).nixfmt);
    };
}
