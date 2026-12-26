{ config, lib, pkgs, inputs, ... }:

{
  imports =
    [       
	./hardware-configuration.nix
  inputs.noctalia-greeter.nixosModules.default
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    "splash"
    "radeon.si_support=0"
    "radeon.cik_support=0"
    "amdgpu.si_support=1"
    "amdgpu.cik_support=1"
    "acpi_backlight=native"
    "amd_pstate=active"
  ];
  boot.kernel.sysctl = {
    "net.ipv4.ip_unprivileged_port_start" = 80;
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  services.input-remapper.enable = true;

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 100;
  };

  nix.settings = {
    # 1. Limit cores used by each compilation process (e.g. 4 or 6 depending on your CPU)
    # 0 means "use all available cores"
    cores = 4;

    # 2. Limit how many separate derivations can build in parallel
    max-jobs = 2;
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  # 3. Prevent system freezes: deprioritize nix-daemon CPU scheduling
  # This guarantees your Wayland session (Niri/audio) always gets CPU priority over the compiler
  systemd.services.nix-daemon.serviceConfig = {
    Nice = 19;
    CPUSchedulingPolicy = lib.mkForce "batch";
  };

  # Deduplicate identical files in /nix/store automatically
  nix.settings.auto-optimise-store = true;

  # Automatically delete old NixOS generations older than 7 days
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Limit systemd-boot menu to the last 10 generations (prevents /boot from filling up)
  boot.loader.systemd-boot.configurationLimit = 10;

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    open = false;

    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };

      amdgpuBusId = "PCI:5:0:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  networking.hostName = "nixos-btw";
  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;
  networking.firewall.allowedTCPPorts = [ 3000 ];
  networking.firewall.trustedInterfaces = [ "virbr0" "virbr1" ];
  # networking.firewall.trustedInterfaces = [ "virbr0" "virbr1" "incusbr0"];


  #services.getty.autologinUser = "manit";
  services.greetd.enable = true;
  services.flatpak.enable = true;
  services.displayManager.noctalia-greeter = {
    enable = true;
  };
  services.upower.enable = true;  

  services.power-profiles-daemon.enable = false;

  services.auto-cpufreq.enable = true;
  powerManagement.powertop.enable = true;
  services.auto-cpufreq.settings = {
    battery = {
      governor = "powersave";
      turbo = "never";
      energy_performance_preference = "power";
    };
    charger = {
      governor = "performance";
      turbo = "auto";
      energy_performance_preference = "performance";
    };
  };

  services.udev.extraRules = ''
  ACTION=="change", SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="0", RUN+="${pkgs.bash}/bin/bash -c 'echo 1 > /sys/class/drm/card1-eDP-1/amdgpu/panel_power_savings'"
  ACTION=="change", SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="1", RUN+="${pkgs.bash}/bin/bash -c 'echo 0 > /sys/class/drm/card1-eDP-1/amdgpu/panel_power_savings'"
'';
  systemd.user.services.niri-auto-refresh = {
    description = "Switch Niri eDP-1 refresh rate on AC/battery changes";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];

    serviceConfig = {
      Restart = "on-failure";
      RestartSec = 2;
      ExecStart = pkgs.writeShellScript "niri-auto-refresh" ''
        set -u

        find_socket() {
          if [ -n "''${NIRI_SOCKET:-}" ] && [ -S "$NIRI_SOCKET" ]; then
            printf '%s\n' "$NIRI_SOCKET"
            return 0
          fi
          ${pkgs.coreutils}/bin/ls -t "/run/user/$(${pkgs.coreutils}/bin/id -u)"/niri.*.sock 2>/dev/null | ${pkgs.coreutils}/bin/head -n 1
        }

        is_ac_online() {
          for ps in /sys/class/power_supply/*; do
            [ -r "$ps/online" ] || continue
            [ -r "$ps/type" ] && [ "$(${pkgs.coreutils}/bin/cat "$ps/type")" = "Battery" ] && continue
            [ "$(${pkgs.coreutils}/bin/cat "$ps/online")" = "1" ] && return 0
          done
          return 1
        }

        last_state=""
        apply_rate() {
          local sock state mode
          sock="$(find_socket)"
          [ -n "$sock" ] || return 0

          if is_ac_online; then
            state="ac"
            mode="1920x1080@120.213"
          else
            state="battery"
            mode="1920x1080@60.206"
          fi

          if [ "$state" != "$last_state" ]; then
            NIRI_SOCKET="$sock" ${pkgs.niri}/bin/niri msg output eDP-1 mode "$mode" && last_state="$state"
          fi
        }

        # Wait briefly for Niri's socket on login, then set initial rate
        for _ in 1 2 3 4 5; do
          [ -n "$(find_socket)" ] && break
          ${pkgs.coreutils}/bin/sleep 1
        done
        apply_rate

        # Watch kernel power_supply events (line-buffered so switches are instant)
        ${pkgs.coreutils}/bin/stdbuf -oL ${pkgs.systemd}/bin/udevadm monitor --udev --subsystem-match=power_supply | while IFS= read -r _; do
          apply_rate
        done
      '';
    };
  };

  # services.tailscale.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  hardware.bluetooth = {
  	enable = true;
  	powerOnBoot = false;
  };
  services.logind.settings.Login = {
  	HandleLidSwitch = "suspend";
  };


  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    
    config = {
      niri = {
        default = lib.mkForce [ "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [ "gtk" ];
      };
    };
  };

  environment.sessionVariables = {
    GTK_USE_PORTAL = "1";
    NIXOS_OZONE_WL = "1";
    RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
  };


  time.timeZone = "Asia/Kolkata";

  users.users.manit = {
	isNormalUser = true;
	shell = pkgs.zsh;
	extraGroups = [ "wheel" "networkmanager" "video" "adbusers" "libvirtd" ];
	# extraGroups = [ "wheel" "networkmanager" "video" "adbusers" "libvirtd" "incus-admin"];
	packages = with pkgs; [
		tree
	];
  };

  programs.firefox.enable = true;
  programs.niri.enable = true;
  programs.zsh.enable = true;
  programs.dconf.enable = true;

  programs.nix-ld = {
    enable = true;
    
    # Expose these libraries to standard unpatched binaries
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      
      # OpenCV GUI Dependencies
      libxcb
      libGL
      glib
    ];
  };
  
  #services.ollama = {
  #  enable = true;
  #  package = pkgs.ollama-cuda;
  #  loadModels = [ "llama3.2:3b" ];
  #};

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
  };


  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings.dns_enabled = true;
  };
  environment.sessionVariables = {
    DOCKER_HOST = "unix:///run/user/1000/podman/podman.sock";
  };
  systemd.tmpfiles.rules = [
    "L+ /run/docker.sock - - - - /run/user/1000/podman/podman.sock"
  ];

  # virtualisation.incus.enable = true;
  networking.nftables.enable = true;

  # hardware.ksm.enable = true;
  virtualisation.containers.registries.settings = {
      search = [ "docker.io" ];
  };
  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.gamemode.enable = true;
  programs.gamescope.enable = true;


  environment.systemPackages = with pkgs; [
  neovide
  nixd
	bun
  gopls
  go
  uv
  docker-compose
  dbgate
  python3
  openjdk
  rust-analyzer
  cargo
  sqlx-cli
  cargo-watch
  rustc
  rustfmt
  clippy
  cargo-shuttle
  scrcpy
  android-file-transfer
  android-tools
  heimdall
  android-studio
  input-remapper
  nodejs
  prisma
  vscode
  antigravity-ide
  opencode
	wget
  sshfs
  gnupg
	aria2
  pokemon-colorscripts 
	zoxide
	pure-prompt
	xwayland-satellite
  powertop
  distrobox
  gamescope
  ncdu
	foot
	fastfetch
  wf-recorder
  kanshi
	brightnessctl
	git
  pass
	grim
  pandoc
  libreoffice
  unzip
  texliveMedium
	imagemagick
	swaybg
  swayimg
  upscayl
	slurp
	wiremix
	librepods
	sptlrx
	yazi
  mnamer
  pdftk
	playerctl
	mpv
  stremio-linux-shell
  ffmpeg
	tor
	yt-dlp
  nchat
  telegram-desktop
	ncmpcpp
  rmpc
	gcc
	wl-clipboard
  wlrctl
  warpd
  brave-origin
  chromium
  en-croissant
  stockfish
  lc0
  maia3
  (heroic.override {
      extraPkgs = pkgs': with pkgs'; [
        gamescope
        gamemode
      ];
  })
  ];


  nixpkgs.config = {
  	allowUnfree = true;
  };
  
  fonts.packages  = with pkgs; [
	  nerd-fonts.jetbrains-mono
  ];
  
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  system.stateVersion = "26.05";
}
