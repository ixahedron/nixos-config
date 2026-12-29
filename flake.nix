{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Every directory under hosts/ is one machine, named by its hostname.
  outputs = { self, nixpkgs, nixos-hardware, nix-index-database }: {
    nixosConfigurations = builtins.mapAttrs
      (host: _: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit nixos-hardware; };
        modules = [
          ./configuration.nix
          ./hosts/${host}
          # nix-index with a prebuilt database replaces command-not-found.
          nix-index-database.nixosModules.nix-index
          {
            programs.nix-index-database.comma.enable = true;
            # nix-shell, nix run and <nixpkgs> MUST resolve to the system's pinned nixpkgs.
            nix.registry.nixpkgs.flake = nixpkgs;
            nix.nixPath = [ "nixpkgs=${nixpkgs}" ];
            system.configurationRevision = self.rev or self.dirtyRev or null;
          }
        ];
      })
      (nixpkgs.lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./hosts));
  };
}
