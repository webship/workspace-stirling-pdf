# Changelog

## 1.0.1 (2026-12-27)

- #3 Build under the network lock and wait without a sleep loop: `ddev config`, `ddev start`/`restart` and the
  delete before a build hold the machine's ddev lock (the one the dashboard and the core's ddev wrapper hold), and
  the wait for the app is curl asking again; `wait` and `lock_wait` in `core/config/plugin.stirling-
  pdf.settings.yml`.

## 1.0.0 (2026-12-21)

- First release: the builder `cmd-stirling-pdf-project.sh` (the web PDF toolkit 3.6.2 from its official ultra-lite
  image in a DDEV project of its own: no login, no accounts, no server-side file storage; analytics and the update
  check off; its web app and API at the project's address, each container capped at 1 GB; `--install` gives it the
  test settings of `@webship-js/stirling-pdf-steps`), the CLI tool `cmd-tools-stirling-pdf-cli.sh` (status, `--api`,
  `--unavailable`, `--restart`, `--logs`, `--counts`), the testing hook that wires the step pack into the testing
  setup, and the AI items: the agents `stirling-pdf-site-builder` and `stirling-pdf-tester`, the skill
  `stirling-pdf-scenarios`, the command `/stirling-pdf-test` and two prompts.
