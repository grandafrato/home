{
  description = "nix config for lachlan";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    nixos-hardware = {
      url = "github:nixos/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lix = {
      url = "https://git.lix.systems/lix-project/lix/archive/main.tar.gz";
      flake = false;
    };
    lix-module = {
      url = "https://git.lix.systems/lix-project/nixos-module/archive/main.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.lix.follows = "lix";
    };
    ashell = {
      url = "github:MalpenZibo/ashell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niri-nix.url = "git+https://codeberg.org/BANanaD3V/niri-nix";
  };

  outputs = {
    nixpkgs,
    home-manager,
    stylix,
    nixvim,
    nixos-hardware,
    lix-module,
    niri-nix,
    ashell,
    ...
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };
    niriPkgs = niri-nix.packages.${system};
    ashellPkgs = ashell.packages.${system};
  in {
    nixosConfigurations.chargeman-ken = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit niriPkgs;};
      modules = [
        ./laptop/hardware-configuration.nix
        ./laptop/configuration.nix
        ./configuration.nix
        nixos-hardware.nixosModules.lenovo-thinkpad-x1-10th-gen
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useUserPackages = true;
            users."lachlan" = ./home.nix;
            sharedModules = [
              stylix.homeModules.stylix
              niri-nix.homeModules.default
              niri-nix.homeModules.stylix
            ];
            extraSpecialArgs = {inherit nixvim niriPkgs ashellPkgs;};
          };
        }
        stylix.nixosModules.stylix
        lix-module.nixosModules.default
      ];
    };

    nixosConfigurations.kryton = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit niriPkgs;};
      modules = [
        ./desktop/hardware-configuration.nix
        ./desktop/configuration.nix
        ./configuration.nix
        nixos-hardware.nixosModules.common-cpu-amd-pstate
        nixos-hardware.nixosModules.common-pc-ssd
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useUserPackages = true;
            users."lachlan" = ./home.nix;
            sharedModules = [
              stylix.homeModules.stylix
              niri-nix.homeModules.default
              niri-nix.homeModules.stylix
            ];
            extraSpecialArgs = {inherit nixvim niriPkgs ashellPkgs;};
          };
        }
        stylix.nixosModules.stylix
        lix-module.nixosModules.default
      ];
    };
    formatter.${system} = pkgs.alejandra;
  };
}
