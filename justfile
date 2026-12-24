hostname := `uname -n`
username := `whoami`
profile := `echo "$(whoami)@$(uname -n)"`

# List all the just commands
default:
  @just --list

[group('hl-desktop')]
build: 
  nix build .\#homeConfigurations."{{profile}}".activationPackage

[group('hl-desktop')]
build-debug: 
  nix build .#homeConfigurations.{{profile}}.activationPackage --show-trace --verbose

[group('hl-desktop')]
switch:
  ./result/home-path/bin/home-manager switch --flake .

[group('hl-desktop')]
switch-debug: 
  ./result/sw/bin/darwin-rebuild switch --flake . --show-trace --verbose

# host defaults to the machine you run on; pass a name to target another (e.g. scytale)
[group('os')]
build-os host=hostname:
  sudo nixos-rebuild switch --flake .#{{host}}

[group('os')]
build-os-debug host=hostname:
  sudo nixos-rebuild switch --flake .#{{host}} --show-trace --verbose

[group('os')]
build-os-dry-run host=hostname:
  sudo nixos-rebuild switch --flake .#{{host}} --dry-run

[group('os')]
build-os-check host=hostname:
  nix build .#nixosConfigurations.{{host}}.config.system.build.toplevel

# Build the aarch64 SD-card image to flash a Pi (emulated via qemu-user-static).
# Requires qemu aarch64 binfmt registered on the host; berkeleytrue is a nix
# trusted-user, so --extra-platforms is honored without editing nix.conf.
[group('os')]
build-image host="scytale":
  nix build .#nixosConfigurations.{{host}}.config.system.build.sdImage --extra-platforms aarch64-linux
  mkdir -p images
  # 'result' is a read-only store symlink; copy the image out with the host
  # name in the filename so multiple hosts' images coexist.
  install -m 644 result/sd-image/*.img.zst images/{{host}}.img.zst
  @echo "image: images/{{host}}.img.zst"

# Update all the flake inputs
[group('nix')]
up:
  nix flake update

# Update specific input
# Usage: just upp nixpkgs
[group('nix')]
upd input:
  nix flake update {{input}}

# List all generations of the system profile
[group('nix')]
history:
  nix profile history --profile /nix/var/nix/profiles/system

# Open a nix shell with the flake
[group('nix')]
repl:
  nix repl -f flake:nixpkgs

[group('nix')]
fmt:
  # format the nix files in this repo
  nix fmt
