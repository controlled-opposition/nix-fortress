# Repository instructions

- Run `just check` before finishing. It must pass.
- Keep code flat. The limits are the ast-grep rules in [`rules/`](./rules/) and every nib rule, hints included.
- Fix the code instead of loosening, removing or working around a rule. Ask the user before changing a rule or adding an ignore.
- nib ignores are not allowed. An approved ast-grep ignore needs a reason above it:

  ```nix
  # The reason for the exception.
  # ast-grep-ignore: no-update
  ```

- Give every new rule passing and failing examples in [`rule-tests/`](./rule-tests/).
- Write module tests as one plain config and its expected files. Do not add fixture builders.
- Do not add inputs to the root flake. Development inputs belong in [`dev/flake.nix`](./dev/flake.nix).
- Write commit messages as [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/), such as `feat: add typed binds` or `fix(dev): fetch inputs before linting`.
