ast-grep test --skip-snapshot-tests
ast-grep scan --error=unused-suppression
find . -name '*.nix' -exec awk -f dev/ignore-policy.awk {} +
