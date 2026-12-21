import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import os from 'os';
import path from 'path';
import { spawnSync } from 'child_process';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const FUNCTIONS = path.join(PKG, 'scripts', 'functions', 'fun-stirling-pdf.sh');

// The cucumber.js webship-js scaffolds, as far as the testing hook reads it.
const SCAFFOLD = `module.exports = {
  default: {
    requireModule: ['tsx/cjs'],
    require: [
      'node_modules/webship-js/tests/step-definitions/**/*.js',          // Webship-js core step definitions.
      'tests/step-definitions/**/*.js',                                  // Your custom step definitions.
    ],
    paths: ['tests/features/**/*.feature'],
    worldParameters: {
      launchUrl: process.env.LAUNCH_URL || 'http://localhost:8080',
    },
  },
};
`;

/**
 * A project folder with the testing stack scaffolded, and the tooling folder the installer would have filled. An app
 * of this plugin has the builder's .ddev/config.stirling-pdf.yaml.
 */
function project(kind: 'stirling-pdf' | 'drupal') {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'stirling-pdf-plugin-'));
  const dir = path.join(root, 'dev', 'site1');
  fs.mkdirSync(path.join(dir, '.ddev'), { recursive: true });
  fs.writeFileSync(path.join(dir, '.ddev', 'config.yaml'), `name: site1\ntype: ${kind === 'drupal' ? 'drupal11' : 'php'}\n`);
  if (kind === 'stirling-pdf') {
    fs.writeFileSync(path.join(dir, '.ddev', 'config.stirling-pdf.yaml'), 'web_environment:\n  - STIRLING_PDF_URL=http://stirlingpdf:8080\n');
  }
  fs.writeFileSync(path.join(dir, 'cucumber.js'), SCAFFOLD);
  fs.writeFileSync(path.join(dir, 'package.json'), JSON.stringify({ name: 'site1', devDependencies: { 'webship-js': '^2.0.22' } }, null, 2));
  const scripts = path.join(root, 'core', 'scripts');
  const plugin = path.join(scripts, 'plugins', 'stirling-pdf');
  fs.mkdirSync(plugin, { recursive: true });
  fs.copyFileSync(path.join(PKG, 'testing/site.feature'), path.join(plugin, 'site.feature'));
  return { root, dir, scripts };
}

/**
 * Run bash with the plugin's functions sourced and `ddev` replaced by a recorder of its command lines.
 */
function bash(script: string, env: Record<string, string> = {}) {
  const fake = [
    'ddev() {',
    '  echo "ddev $*" >> "${DDEV_LOG:-/dev/null}" ;',
    '  local body ; body="$(printf "%s" "$*" | sed -n "s#.*--data-binary @/var/www/html/\\([^ ]*\\).*#\\1#p")" ;',
    '  if [ -n "${body}" ] && [ -f "${body}" ] ; then stat -c %a "${body}" >> "${DDEV_STDIN:-/dev/null}" ; cat "${body}" >> "${DDEV_STDIN:-/dev/null}" ; fi ;',
    '  case "$*" in',
    '    *"curl"*) echo \'{}\' ;;',
    '    *) if [ ! -t 0 ] ; then cat > /dev/null ; fi ;;',
    '  esac',
    '  return 0 ;',
    '}',
  ].join('\n');
  return spawnSync('bash', ['-c', `${fake}\nsource ${FUNCTIONS}\n${script}`], { encoding: 'utf8', env: { ...process.env, ...env } });
}

test('this edition has no accounts: the core\'s user tools find an empty list and change nothing', () => {
  const p = project('stirling-pdf');
  const log = path.join(p.root, 'ddev.log');
  const r = bash('distribution_name=stirling-pdf ; set_${distribution_name}_users ; echo "users=${#users[@]}" ; add_${distribution_name}_users ; cancel_${distribution_name}_users', { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1', DDEV_LOG: log });
  assert.strictEqual(r.status, 0, r.stderr + r.stdout);
  assert.match(r.stdout, /^users=0$/m);
  assert.match(r.stdout, /no accounts .* none to add/);
  assert.match(r.stdout, /no accounts .* none to remove/);
  assert.ok(!fs.existsSync(log), 'nothing ran in the containers');
});

test('the builder refuses a bad name before it changes anything', () => {
  const p = project('stirling-pdf');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', DDEV_LOG: path.join(p.root, 'ddev.log') };
  const fn = 'trim_project_name() { : ; } ; drop_database() { echo dropped ; } ; ddev_nodejs_version() { echo 24 ; } ; ddev_up() { : ; } ;';
  const name = bash(`${fn} stirling_pdf_build`, { ...env, PROJECT_NAME: 'My_Site' });
  assert.notStrictEqual(name.status, 0);
  assert.match(name.stdout, /must be small letters, digits and dashes/);
  assert.doesNotMatch(name.stdout, /dropped/, 'nothing was dropped');
});

test('the project files: the app alone, nginx in front, the claim; English only with --install', () => {
  const p = project('stirling-pdf');
  const r = bash(`PROJECT_NAME=site1 ; stirling_pdf_write_ddev_config "${p.dir}" yes`);
  assert.strictEqual(r.status, 0, r.stderr);
  const compose = fs.readFileSync(path.join(p.dir, '.ddev', 'docker-compose.stirling-pdf.yaml'), 'utf8');
  assert.match(compose, /image: stirlingtools\/stirling-pdf:3\.6\.2-ultra-lite/);
  assert.match(compose, /SECURITY_ENABLELOGIN: "false"/);
  assert.match(compose, /LANGS: "en_GB,en_US"/);
  assert.match(compose, /container_name: ddev-\$\{DDEV_SITENAME\}-stirlingpdf/, 'the compose variable is written for the container tool, not expanded');
  assert.doesNotMatch(compose, /docker\.sock:|\/proc:|\/sys:/, 'nothing of the host is mounted');
  const nginx = fs.readFileSync(path.join(p.dir, '.ddev', 'nginx_full', 'nginx-site.conf'), 'utf8');
  assert.match(nginx, /proxy_pass \$app;/);
  assert.match(nginx, /client_max_body_size 64m;/, 'uploads pass');
  assert.ok(fs.existsSync(path.join(p.dir, '.ddev', 'config.stirling-pdf.yaml')));
  const installed = bash(`stirling_pdf_is_installed "${p.dir}" && echo yes`);
  assert.match(installed.stdout, /^yes$/m);
  // Without --install: every language the app ships.
  const bare = bash(`PROJECT_NAME=site1 ; stirling_pdf_write_ddev_config "${p.dir}" no`);
  assert.strictEqual(bare.status, 0, bare.stderr);
  assert.match(fs.readFileSync(path.join(p.dir, '.ddev', 'docker-compose.stirling-pdf.yaml'), 'utf8'), /LANGS: ""/);
  assert.strictEqual(bash(`stirling_pdf_is_installed "${p.dir}" && echo yes`).stdout, '');
});

test('the testing hook adds the pack, the tags and the pack\'s settings, once', () => {
  const p = project('stirling-pdf');
  const env = { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' };
  const first = bash(`testing_configure_stirling_pdf "${p.dir}"`, env);
  assert.strictEqual(first.status, 0, first.stderr + first.stdout);
  const pkg = JSON.parse(fs.readFileSync(path.join(p.dir, 'package.json'), 'utf8'));
  assert.strictEqual(pkg.devDependencies['@webship-js/stirling-pdf-steps'], '^2.0.0');
  const cucumber = fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8');
  assert.match(cucumber, /'node_modules\/webship-js\/tests\/step-definitions\/\*\*\/\*\.js',.*\n\s+'node_modules\/@webship-js\/stirling-pdf-steps\/tests\/step-definitions\/\*\*\/\*\.js',/, 'the pack after webship-js');
  assert.match(cucumber, /tags: process\.env\.CUCUMBER_TAGS \|\| 'not @wip and not @must-fail',/);
  assert.match(cucumber, /pdfTools: \{ runWait: Number\(process\.env\.PDF_TOOLS_RUN_WAIT\) \|\| 40000 \},/, 'the pack\'s settings');
  assert.match(cucumber, /javascript: \{ mode: .*ignore: 'Failed to load resource\|status of 404\|damaged\|processFiles/, 'the console noise of this edition');
  assert.doesNotMatch(cucumber, /users:/, 'no users registry: this edition has no accounts');
  assert.match(cucumber, /process\.env\.LAUNCH_URL \|\| 'https:\/\/site1\.ddev\.site'/, 'the address of the app');
  const feature = fs.readFileSync(path.join(p.dir, 'tests', 'features', 'site.feature'), 'utf8');
  assert.match(feature, /Given I am on the PDF tools/, 'a first feature');
  // A second run adds nothing and resets nothing.
  const again = bash(`testing_configure_stirling_pdf "${p.dir}"`, env);
  assert.strictEqual(again.status, 0, again.stderr);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), cucumber, 'the second run changes nothing in cucumber.js');
});

test('the testing hook leaves a project of another platform alone', () => {
  const p = project('drupal');
  const r = bash(`testing_configure_stirling_pdf "${p.dir}"`, { WORKSPACE_ROOT: p.root, WORKSPACE_SCRIPTS: p.scripts, doc_name: 'dev', PROJECT_NAME: 'site1' });
  assert.strictEqual(r.status, 0, r.stderr);
  assert.strictEqual(fs.readFileSync(path.join(p.dir, 'cucumber.js'), 'utf8'), SCAFFOLD);
  assert.strictEqual(r.stdout, '');
});
