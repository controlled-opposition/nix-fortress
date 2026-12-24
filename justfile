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

# Build the module test
test:
    nix build ./dev#checks.x86_64-linux.module --no-link --print-build-logs

# Run lint and all flake checks
check: lint
    nix flake check ./dev

# Update dev inputs, or only the named ones
update *inputs:
    nix flake update --flake ./dev {{ inputs }}

[private]
fetch:
    @nix flake archive ./dev
