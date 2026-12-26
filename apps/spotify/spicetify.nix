{ config, pkgs, inputs, ... }:

{
	imports = [
		inputs.spicetify-nix.homeManagerModules.default
	];

	home.packages = [
    		(pkgs.writeShellScriptBin "spotify-wayland" ''
      		rm -f ~/.cache/spotify/Singleton* || true
      		exec spotify --enable-features=UseOzonePlatform --ozone-platform=wayland "$@"
    		'')
  	];

	  xdg.desktopEntries.spotify = {
	    name = "Spotify";
	    genericName = "Music Player";
	    icon = "spotify-client";
	    exec = "spotify-wayland %U";
	    terminal = false;
	    categories = [ "Audio" "Music" "Player" "AudioVideo" ];
	  };

	programs.spicetify =
	let
	  spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
	in
	{
	  enable = true;

	  enabledExtensions = with spicePkgs.extensions; [
	    adblock
	    hidePodcasts
	    shuffle
	  ];
	  enabledCustomApps = with spicePkgs.apps; [
	    newReleases
	    marketplace
	    ncsVisualizer
	  ];
	  enabledSnippets = with spicePkgs.snippets; [
	    rotatingCoverart
	    pointer
	  ];

	  theme = spicePkgs.themes.catppuccin;
  	  colorScheme = "mocha";
	};
}
