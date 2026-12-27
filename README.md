<p align="center"><img src="https://raw.githubusercontent.com/webship/stirling-pdf-steps/2.0.x/assets/logo.svg" alt="Stirling-PDF logo" width="120"></p>

# @webship.co/workspace-stirling-pdf

<!-- links:start -->
**Links:** [npm](https://www.npmjs.com/package/@webship.co/workspace-stirling-pdf) · [GitHub](https://github.com/webship/workspace-stirling-pdf) · [Issues](https://github.com/webship/workspace-stirling-pdf/issues) · [Releases](https://github.com/webship/workspace-stirling-pdf/releases) · [Webship Workspace](https://webship.co/docs/webship-workspace/1.0.x)
<!-- links:end -->

Stirling-PDF for the [Webship Workspace](https://github.com/webship/workspace) dashboard: a builder that makes the web
PDF toolkit in containers (from its official ultra-lite image: no login, no accounts, no server-side file storage),
with its web app and its API at the project's address; the test settings of the step pack; a tool that reads its
status, its API, the operations it does not offer, its log and what it holds; the
[Stirling-PDF step pack](https://github.com/webship/stirling-pdf-steps) wired into the workspace's testing setup; and
its AI items (two agents, a skill, a command and two prompts), each listed in the workspace folder of its kind.

The workspace is container-based (DDEV by default): a site is a row like any other, so the row menus the core draws
(start, stop, launch, clone, remove, tests) work on it unchanged. The plugin claims its sites with a file of its own
(`.ddev/config.stirling-pdf.yaml`). This edition has no accounts, so the Tests menu's test users find an empty list.

It is made from the reference platform plugin, `@webship.co/workspace-wordpress`.

## Install

```bash
cd ~/workspace
bash core/scripts/plugins.sh --require @webship.co/workspace-stirling-pdf --with-needs   # npm install into the dashboard
bash core/scripts/plugins.sh --activate stirling-pdf --with-needs                        # plugins.stirling-pdf in settings.yml
bash core/scripts/plugins.sh --install stirling-pdf                                      # commands, functions, args, AI items
bash core/scripts/plugins.sh --configure stirling-pdf                                    # nothing to configure: it has no settings file
```

Or the same steps with the core's command line, from the workspace: `webship-workspace plugin require stirling-pdf --with-needs`, then `plugin activate`, `plugin install` (and `plugin configure`) with the same name.

The same four steps are buttons on the dashboard's **Settings → Plugins** page. `--install` is idempotent.
`--uninstall` removes what it placed; an AI item you edited stays. `--remove stirling-pdf` then takes the package out
of the dashboard.

Everything the plugin carries lands in the folder it belongs to, when that folder is an active workspace folder:

| What | Lands in |
| --- | --- |
| `cmd-stirling-pdf-project.sh`, `cmd-tools-stirling-pdf-cli.sh` | every active sites folder: `dev/`, `test/`, `sandboxes/`, `demos/` |
| The agents `stirling-pdf-site-builder`, `stirling-pdf-tester` | `ai-agents/` |
| The skill `stirling-pdf-scenarios` | `ai-skills/` |
| The command `/stirling-pdf-test` | `ai-commands/` |
| The prompts `stirling-pdf-build-and-test`, `stirling-pdf-scenarios-for-an-area` | `ai-prompts/` |

There they are listed like any other item of the folder, and installed into Claude Code from there.

## What it needs

A workspace starts empty, so the manifest says what else this plugin needs (`needs`):

- one sites folder, for the builder and the tool: `dev`, `test`, `sandboxes`, `demos` (`dev` is the one added when none is there). The folder also carries `cmd-tools-testing.sh`, which this plugin's testing hook answers to.
- `ai-agents`, `ai-skills`, `ai-commands` and `ai-prompts`: the AI folders its agents, its skill, its command and its prompts are placed in.

`--require` says so, `--activate` and `--install` stop until the workspace has them, and `--with-needs` adds what is missing first:

```bash
bash core/scripts/plugins.sh --activate stirling-pdf --with-needs   # dev and the four AI folders are required, activated and installed first
bash core/scripts/plugins.sh --install stirling-pdf
```

Everything the builder runs for a site runs in containers, through the container tool the workspace already needs:
the app is a service of the project, and every call to its API runs in the web container. The plugin asks for no
command of its own on the machine. Its sites run on DDEV, the workspace's default runtime; the builder does not offer
the other runtimes of the workspace yet.

A site is two containers, each capped at 1 GB: the web container (nginx in front of the app) and `stirlingpdf` (the
app, one Java process, about 350 MB in use; its heap follows the cap). Nothing is published on the machine.

## The open-source edition only

Stirling-PDF's core is under the MIT licence; some folders of its repository hold the vendor's own licence and the
paid and login features. The builder runs the **official ultra-lite image**, which is built without those additional
features:

- **no login, no accounts, no server-side file storage**: files a person adds stay in the browser;
- analytics (PostHog, Scarf), the update check and URL-to-PDF are off;
- no licence key, no trial and no sign-in to any vendor service, ever.

The image has no OCR engine, Ghostscript or qpdf, so OCR, auto-rotate and a few conversions are greyed out in the app
(`cmd-tools-stirling-pdf-cli.sh <site> --unavailable` lists them). Merge, split, rotate, compress and most other tools
run.

## What the package holds

| File | What it is |
| --- | --- |
| `commands/cmd-stirling-pdf-project.sh` | The builder, in the Build list as **Stirling-PDF (the web PDF toolkit, no login)**, installed in every sites folder |
| `commands/cmd-tools-stirling-pdf-cli.sh` | The run of a site: what it is, a path of its API, the operations it does not offer, a restart, its log, what it holds |
| `scripts/functions/fun-stirling-pdf.sh` | The functions both call, and the hooks the core's tools look for (`set_stirling_pdf_users`, `add_stirling_pdf_users`, `cancel_stirling_pdf_users`, each also under its dashed name, and `testing_configure_stirling_pdf`) |
| `scripts/args/arg-stirling-pdf.sh`, `scripts/args/arg-stirling-pdf-cli.sh` | Their arguments |
| `testing/site.feature` | The first feature a site gets when testing is set up |
| `ai/agents/`, `ai/skills/`, `ai/commands/`, `ai/prompts/` | The AI items |
| `features/stirling-pdf.feature` | The plugin's own webship-js feature, run against a dashboard with the plugin installed |
| `src/index.ts` | What the dashboard's assistant is told about Stirling-PDF |
| `i18n/en.json`, `i18n/ar.json` | The strings the plugin draws, and their Arabic |

## What is different from a CMS

| | WordPress (the reference plugin) | Stirling-PDF |
| --- | --- | --- |
| Project | `--project-type=wordpress` | `--project-type=php --webserver-type=nginx-fpm`, no database container; nginx sends every request to the app |
| Recognised by | The DDEV project type | The file `.ddev/config.stirling-pdf.yaml`, the plugin's claim on the project (it tells the web container where the app answers) |
| Getting the code | `wp core download` | The official image `stirlingtools/stirling-pdf` at a pinned release (3.6.2-ultra-lite) |
| Install | `wp core install` | None: the app starts with its settings from the environment of its service |
| Database | MariaDB | None: the app keeps its settings in a volume of the project |
| Accounts | WP-CLI | None: this edition has no login |
| Removing it | `ddev delete` | The same; the settings volume goes with it |

No public domain and no account anywhere: the app answers at `https://<name>.ddev.site` through the container tool's
router.

## The commands

`bash <command> --help` is always safe.

### Build a site

```bash
cd ~/workspace/dev
bash cmd-stirling-pdf-project.sh stirlingpdfsite --install      # with the step pack's test settings
bash cmd-stirling-pdf-project.sh stirlingpdfbare                # every language the app ships
```

| Flag | What it does |
| --- | --- |
| `--install` | The test settings of the step pack: English only (the pack ships its own PDF files) |
| `--add-users` | Nothing: this edition has no accounts |
| `--launch` | Open the app when it is ready |

The app answers at `https://stirlingpdfsite.ddev.site`: the web app at `/`, a tool at `/<tool>` (`/merge`, `/split`),
the API at `/api/`. A project of the same name is deleted first. The first build pulls the image (about 360 MB); a
build after that takes about a minute.


`ddev config`, `ddev start` and `ddev restart` run one at a time on the machine: the builder and its tool hold the
lock the dashboard and the core's ddev wrapper hold (`.ddev-router.lock` in the workspace folder; `WORKSPACE_DDEV_LOCK`
names another file), so two builds never recreate DDEV's router at once. The builder waits for the site by asking it
again, not by sleeping. Two optional keys in `core/config/plugin.stirling-pdf.settings.yml` set how long: `wait` (the
seconds it waits for the site to answer, 240 by default) and `lock_wait` (the seconds it waits for the lock, 1800).

### Work on a site

```bash
bash cmd-tools-stirling-pdf-cli.sh stirlingpdfsite                         # release, test settings, what it holds
bash cmd-tools-stirling-pdf-cli.sh stirlingpdfsite --api /v1/info/status   # a path of the app's API
bash cmd-tools-stirling-pdf-cli.sh stirlingpdfsite --unavailable           # the operations it does not offer, and why
bash cmd-tools-stirling-pdf-cli.sh stirlingpdfsite --restart               # the project's containers restarted
bash cmd-tools-stirling-pdf-cli.sh stirlingpdfsite --logs                  # the end of the app's log
bash cmd-tools-stirling-pdf-cli.sh stirlingpdfsite --counts                # status, operations, settings files, file storage
```

### Test a site

```bash
bash cmd-tools-testing.sh stirlingpdfsite                  # webship-js, the step pack, its settings, a first feature
bash cmd-tools-testing.sh stirlingpdfsite --run            # run the suite in the container
bash cmd-tools-testing.sh stirlingpdfsite --run --path tests/features/site.feature
```

`cmd-tools-testing.sh` is the workspace's own. For a Stirling-PDF site it also adds `@webship-js/stirling-pdf-steps`
to `package.json`, lists its step definitions in `cucumber.js` after webship-js's own, writes the pack's settings (how
long a tool's run may take), the console noise this edition causes (`javascript.ignore`), the tags that keep the
pack's assertions that must fail out of a normal run, and the site's address in place of the starter's
`http://localhost:8080`. It places `tests/features/site.feature` when the project has none. Run it again and it adds
what is missing and keeps what you changed.

A scenario of your own reads like this one, from the step pack's phrases (the skill `stirling-pdf-scenarios` lists
them by area); the PDF files are the pack's own unless the project's `tests/assets/` has its own of that name:

```gherkin
Feature: Rotate a PDF file
  Scenario: One turn clockwise
    Given I am on the PDF tools
    When I choose the "Rotate" tool
    And I add the PDF file "three-pages.pdf"
    And I press "Rotate Clockwise" in the tool
    And I run the tool
    And I download the result
    Then every page of the downloaded PDF should be turned 90 degrees
```

`tests/features/site.feature` and the features of the step pack pass on a site built with `--install`.

## The AI items

`ai/` in the package holds one folder per kind, the manifest's `ai` block names each item, and `--install` places it
in the workspace folder of that kind.

| Kind | Item | Use it to |
| --- | --- | --- |
| Agent | `stirling-pdf-site-builder` | Build, maintain or remove a site with the commands above, in containers only |
| Agent | `stirling-pdf-tester` | Set the testing stack up, look at the app in the Playwright MCP browser first, write scenarios from the pack's steps and run them; a suite keeps nothing on the server and never writes a platform name into a step phrase |
| Skill | `stirling-pdf-scenarios` | Write a scenario from phrases that exist: the pack's steps by area, the PDF files it ships, the traps found on a real site, and five features that pass on a site with the test settings |
| Command | `/stirling-pdf-test <site> [feature or @tag]` | Run the suite of a site from inside a session: set up when missing, match every step, run, report what failed and why |
| Prompt | `stirling-pdf-build-and-test` | Start a session that builds a site, says what it is, sets the testing stack up and runs the first feature |
| Prompt | `stirling-pdf-scenarios-for-an-area` | Start a session that writes and runs the scenarios of one area of the app |

After `--install` each is in its folder on the dashboard. **Install** there puts an agent, a skill or a command into
Claude Code (`~/.claude/agents`, `~/.claude/skills`, `~/.claude/commands`), or from the command line:

```bash
cd ~/workspace/ai-agents   && bash cmd-tools-ai-items.sh stirling-pdf-tester --install
cd ~/workspace/ai-skills   && bash cmd-tools-ai-items.sh stirling-pdf-scenarios --install
cd ~/workspace/ai-commands && bash cmd-tools-ai-items.sh stirling-pdf-test --install
```

A prompt is not installed: it is the whole `claude …` launch command of a new session, and the dashboard's
**New screen** form lists it as a template. By hand, fill the placeholders in and run the command of the file from the
folder it names.

The items are written for any AI CLI, with Claude Code as the default shape: the frontmatter and the file layout are
Claude Code's, the body of each item is plain Markdown that names no tool or feature of one CLI, a command says in
words what its arguments are, and the text between the triple quotes of a prompt can be given to another AI CLI as it
is.

Every step phrase the items show is checked against the definitions of the step pack and of webship-js
(`tests/fixtures/step-definitions.txt`), and every command and flag against the plugin's own.

## Develop it

```bash
npm install     # builds dist/ (TypeScript)
npm run lint
npm test        # the manifest, the commands, the AI items, the functions against a scaffolded project
```

CI runs the same on Node.js 24 and 26, parses every shell script, and runs the plugin's `features/stirling-pdf.feature`
against a dashboard with this plugin installed (`webship/workspace/.github/workflows/plugin-browser-suite.yml`).

## Languages

The strings this plugin draws are in `i18n/en.json`, written from the sources by the core's extractor, and translated in `i18n/ar.json`, which the manifest's `translations` ships. On a dashboard drawn in Arabic the plugin's menus, pages and settings labels are in Arabic; an older dashboard shows the English text.

After changing a text a person reads, run `WORKSPACE_APP=<core>/core/workspace-app npm run i18n` and add its translation to each catalog: `npm test` fails on a string that is not in the catalogs.

## Licence

The plugin is under the ISC licence. Stirling-PDF's core is under the MIT licence; the folders of its repository under
the vendor's own licence (login, accounts, paid features) are not in the image the builder runs. The plugin holds none
of its code: the builder runs the official image.

## Sponsor

Webship-js, its step packs, Webship Workspace and its plugins are free and open source. If they help your team, please [sponsor Webship](https://webship.co/sponsor). Sponsorship keeps them working with every new release of the platforms they test.

---

Logo: the Stirling-PDF favicon (`app/core/src/main/resources/static/favicon.svg` of the 3.6.2 release, in the MIT part
of its repository), shown from the step pack's repository.
