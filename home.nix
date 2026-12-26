{ config, pkgs, inputs, ...}:

{
	home.username = "manit";
	home.homeDirectory = "/home/manit";
	home.stateVersion = "26.05";
	programs.zsh = {
		enable = true;

		autosuggestion.enable = true;
		syntaxHighlighting.enable = true;

		shellAliases = {
			btw = "echo i use nixos btw";
			nsr = "sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos-btw";
      slave="incus exec hadoop-slave -- su - ubuntu";
      nv="neovide --fork";
      steering=''sudo nix-shell -p python3Packages.evdev --run "python3 /home/manit/.local/bin/fgt-xbox360.py"'';
      getqr="zbarcam --raw --oneshot -Sdisable -Sqrcode.enable | head -c -1 | qrencode -s 25 -m 4 -l M -o - | magick - -bordercolor white -border 0x40% png:- | wl-copy -t image/png";
		};

		initContent = ''
		  autoload -U promptinit; promptinit
  		  prompt pure
		  eval "$(zoxide init zsh)"
      export GPG_TTY=$(tty)
      pokemon-colorscripts -r
      # (cat ~/.cache/wal/sequences &)
      rustcp() {
        printf '[package]\nname = "solution"\nversion = "0.1.0"\nedition = "2021"\n\n[[bin]]\nname = "main"\npath = "main.rs"\n' > Cargo.toml
        [ ! -f main.rs ] && touch main.rs
      }
      # Convert any image to the Moonfly palette: usage -> moonfly-wall input.jpg output.png
      moonfly-wall() {
        nix run nixpkgs#lutgen -- apply "$1" -o "''${2:-moonfly-$1}" -- \
          "#080808" "#1c1c1c" "#323437" "#949494" "#b2b2b2" "#e4e4e4" \
          "#ff5454" "#8cc85f" "#e3c78a" "#80a0ff" "#cf87e8" "#79dac8" \
          "#ff5189" "#36c692" "#74b2ff" "#ae81ff"
      }
		'';
		
		profileExtra = ''
		  if [[ -z "$WAYLAND_DISPLAY" ]] && [[ "$XDG_VTNR" = "1" ]] then
		    exec niri-session -l
		  fi
		'';
	};

	services.syncthing = {
  		enable = true;
	};

	services.udiskie = {
    		enable = true;
	};

	services.mpd = {
  		enable = true;
  		musicDirectory = "/home/manit/Music";
  		network.listenAddress = "127.0.0.1";
  
  		extraConfig = ''
    			audio_output {
      				type  "pipewire"
      				name  "Pipewire Output"
    			}
  		'';
	};

  programs.zathura = {
    enable = true;
    options = {
      selection-clipboard = "clipboard";
    };
  };


	home.file.".config/niri".source = ./apps/niri;
	home.file.".config/foot".source = ./apps/foot;
	home.file.".config/sptlrx".source = ./apps/sptlrx;
	home.file.".local/bin".source = ./dots/.local/bin;

	imports = [
		./apps/noctalia/noctalia.nix
		./apps/nvim/default.nix
		./apps/spotify/spicetify.nix
  	];
}
