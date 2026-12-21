/**
 * Stirling-PDF for Webship Workspace: a platform plugin.
 *
 * What the package carries is placed by the installer from the manifest: the builder and the CLI tool in the sites
 * folders, their functions and argparse under core/scripts/plugins/stirling-pdf/ (with the first feature of an app),
 * and its AI items (ai/ in this package) in the folder of their kind: the agents in AI Agents, the skill in AI Skills,
 * the command in AI Commands, the prompts in AI Prompts. The dashboard needs nothing drawn for it: the builder is in
 * the Build list because it is a cmd-*-project.sh, the row menus are the core's, the AI items are listed like any
 * other. What register() adds is what the assistant is told.
 *
 * Everything the dashboard is asked for goes through `api`; this package requires nothing from the dashboard's own
 * files, so it can be installed from npm and removed without a trace.
 */

import type { PluginApi } from '@webship.co/workspace-plugin-api';

/**
 * The plugin's name. A Stirling-PDF site is a DDEV project of type php (nginx in front of the app): the plugin claims
 * it with .ddev/config.stirling-pdf.yaml, and the core's tools call its functions under stirling-pdf.
 */
export const PLATFORM = 'stirling-pdf';

/** The commands the installer places in every sites folder. */
export const COMMANDS = ['cmd-stirling-pdf-project.sh', 'cmd-tools-stirling-pdf-cli.sh'];

/** The agents the installer places in the AI Agents folder. */
export const AGENTS = ['stirling-pdf-site-builder', 'stirling-pdf-tester'];

/** The skill the installer places in the AI Skills folder (a folder each, with its SKILL.md). */
export const SKILLS = ['stirling-pdf-scenarios'];

/** The slash command the installer places in the AI Commands folder. */
export const AI_COMMANDS = ['stirling-pdf-test'];

/** The prompts the installer places in the AI Prompts folder: each a whole launch command for a new session. */
export const PROMPTS = ['stirling-pdf-build-and-test', 'stirling-pdf-scenarios-for-an-area'];

/** What the assistant is told about Stirling-PDF in this workspace. */
export function assistantContext(): string {
  return [
    'Stirling-PDF (a plugin, @webship.co/workspace-stirling-pdf): the web PDF toolkit is built with',
    '`bash cmd-stirling-pdf-project.sh <name> --install` from a sites folder (dev, test, sandboxes, demos):',
    'a DDEV project of type php with no database container, whose nginx sends https://',
    '<name>.ddev.site to the app (the official stirlingtools/stirling-pdf ultra-lite image at a pinned release): its web app and its API.',
    'The ultra-lite image is built without the additional (proprietary) features: no login, no accounts and no server-side file storage; files a person adds stay in the browser; analytics and the update check are off; each container is capped at 1 GB.',
    '`--install` gives it the test settings of the step pack @webship-js/stirling-pdf-steps (English only); the pack ships its own small PDF files.',
    '`bash cmd-tools-stirling-pdf-cli.sh <name>',
    '` says what the app is; `--api',
    ' <path>` reads a path of its API, `--unavailable` lists the operations it does not offer,',
    '`--restart` restarts the project, `--logs` shows the app\'s log, `--counts` says what it holds that a test run could change.',
    '`bash cmd-tools-testing.sh <name>',
    '` sets up webship-js with the Stirling-PDF step pack; `--run` runs the suite.',
    `For Stirling-PDF work, hand over to the agents ${AGENTS.map((a) => `\`${a}\``).join(' and ')}.`,
    `The plugin also places the skill ${SKILLS.map((a) => `\`${a}\``).join(', ')} (the step pack's phrases, by area) in ai-skills/,`,
    `the command ${AI_COMMANDS.map((a) => `\`/${a} <site>\``).join(', ')} in ai-commands/ and the prompts ${PROMPTS.map((a) => `\`${a}\``).join(' and ')} in ai-prompts/.`,
    'Never enter a licence key, never turn on login or the paid features, and never sign in to the vendor\'s services.',
  ].join(' ');
}

export function register(api: PluginApi): void {
  api.addAssistantContext(assistantContext);
}
