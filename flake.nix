{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    wl_shimeji = {
      url = "git+https://github.com/tomo-x7/wl_shimeji?submodules=1"; # We have to use git to pull the submodules
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wl_shimeji_sway = {
      url = "git+https://github.com/tomo-x7/wl_shimeji.swaysupport";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.wl_shimeji.follows = "wl_shimeji";
    };
  };
  outputs = { self, nixpkgs, sops-nix, home-manager, ... }@inputs:
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
    homenix = ./nixos/home.nix;
  in
  {
    nixosConfigurations = {
    	tomo-nix = nixpkgs.lib.nixosSystem {
    		inherit system;
    		specialArgs = { inherit inputs; };
    		modules = [
    			./nixos/configuration.nix
    			sops-nix.nixosModules.sops
    			home-manager.nixosModules.home-manager
    			{
    			  home-manager.useGlobalPkgs = true;
    			  home-manager.useUserPackages = true;
    			  home-manager.extraSpecialArgs = { inherit inputs; };
    			  home-manager.users.tomo = import homenix;
    			}
    		];
    	};
    };
    homeConfigurations.tomo = home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = { inherit inputs; };
      modules = [ (import homenix) ];
    };
    devShells.${system}.sops = pkgs.mkShell {
    	packages = [ pkgs.sops ];
    	SOPS_AGE_KEY_FILE = "/var/lib/sops/key.txt";
    };
  };
}
