{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  # Every directory under hosts/ is one machine, named by its hostname.
  outputs = { self, nixpkgs }: {
    nixosConfigurations = builtins.mapAttrs
      (host: _: nixpkgs.lib.nixosSystem {
        modules = [
          ./configuration.nix
          ./hosts/${host}
          {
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
