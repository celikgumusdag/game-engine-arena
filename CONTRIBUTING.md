# Contributing

1. Fork the repository and create a branch.
2. Set up what is listed in [REQUIREMENTS.md](REQUIREMENTS.md), then run `npm install`.
3. Run `npm test` before opening a pull request.

## Conventions

- Everything is in English: code, comments, game text and documentation.
- Keep it fair. A feature or an optimization belongs in every engine or in none.
- Never make up or change a result. Results come from a measurement and name the engine version and the machine.
- Engine versions live in `engines.json`. Update the table in the README with them.
- The pre-commit hook raises the version with every commit. Add a line for your change to [VERSIONS.md](VERSIONS.md).
