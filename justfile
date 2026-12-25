export NIB_USER_CONFIG := ""

nib_paths := ". ../modules ../flake.nix"

[private]
default:
    @just --list

# Format all files
fmt:
    treefmt
    just --fmt

# Run every lint
lint: nib flatness

# Run every nib rule, including those that need evaluation
[working-directory('dev')]
nib: fetch
    strict-nib --eval {{ nib_paths }}

# Test and run the flatness rules
flatness:
    flatness

# Apply nib's fixes, including unsafe ones, then format
[working-directory('dev')]
fix: fetch && fmt
    nib check --eval --fix {{ nib_paths }}

# Build the module tests
test:
    nix build ./dev#checks.x86_64-linux.module ./dev#checks.x86_64-linux.mastercomfig ./dev#checks.x86_64-linux.weapons ./dev#checks.x86_64-linux.binds ./dev#checks.x86_64-linux.settings ./dev#checks.x86_64-linux.hud --no-link --print-build-logs

# Run lint and all flake checks
check: lint
    nix flake check ./dev

# Update dev inputs, or only the named ones
update *inputs:
    nix flake update --flake ./dev {{ inputs }}

# Update mastercomfig's version, hashes and module levels
update-mastercomfig:
    update-mastercomfig

# Update the stock weapon scripts and crosshair images
update-weapons:
    update-weapons

# Update the settings from the Advanced Options menu
update-settings:
    update-settings

# Update the HUDs from mastercomfig's hud-db
update-huds:
    update-huds

[private]
fetch:
    @nix flake archive ./dev
