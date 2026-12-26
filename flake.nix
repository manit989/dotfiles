{
	description = "Nix OS";

	inputs = {
		nixpkgs.url = "nixpkgs/nixos-unstable";

		spicetify-nix.url = "github:Gerg-L/spicetify-nix";

		home-manager = {
			url = "github:nix-community/home-manager";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		noctalia = {
			url = "github:noctalia-dev/noctalia";
		};

    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
    };
	};
	
	outputs = inputs@{ nixpkgs, home-manager, ... }: {
		nixosConfigurations.nixos-btw = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";


			specialArgs = { inherit inputs; };


			modules = [
				./configuration.nix

				home-manager.nixosModules.home-manager
				{
					home-manager = {
						useGlobalPkgs = true;
						useUserPackages = true;
						extraSpecialArgs = { inherit inputs; };
						users.manit = import ./home.nix;
						backupFileExtension = "backup";
					};
				}
			];
		};
	};
}
