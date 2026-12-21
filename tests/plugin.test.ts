import test from 'node:test';
import assert from 'node:assert';
import fs from 'fs';
import path from 'path';
import { spawnSync } from 'child_process';

import { register, assistantContext, PLATFORM, COMMANDS, AGENTS } from '../src/index';

// Compiled, these tests run from dist/tests, so the package root is one folder further up.
const PKG = fs.existsSync(path.join(__dirname, '..', 'package.json')) ? path.join(__dirname, '..') : path.join(__dirname, '..', '..');
const read = (f: string) => fs.readFileSync(path.join(PKG, f), 'utf8');
const manifest = JSON.parse(read('package.json')).workspacePlugin;

test('the manifest names the platform, and every file it names ships', () => {
  assert.strictEqual(manifest.name, PLATFORM);
  const named = [...manifest.commands.files, ...manifest.scripts.functions, ...manifest.scripts.args, ...manifest.scripts.machine,
    ...manifest.ai.agents, ...manifest.ai.skills, ...manifest.ai.commands, ...manifest.ai.prompts, ...manifest.features];
  for (const f of named) assert.ok(fs.existsSync(path.join(PKG, f)), `${f} is in the package`);
  assert.deepStrictEqual(manifest.commands.files.map((f: string) => path.basename(f)), COMMANDS);
  assert.deepStrictEqual(manifest.ai.agents.map((f: string) => path.basename(f, '.md')), AGENTS);
  assert.deepStrictEqual(manifest.commands.types, ['sites'], 'the commands go to sites folders only');
  const files: string[] = JSON.parse(read('package.json')).files;
  for (const f of named) assert.ok(files.includes(f.split('/')[0]), `${f} is published with the package`);
  // The machine files land side by side in core/scripts/plugins/stirling-pdf/: no two may share a name.
  const names = manifest.scripts.machine.map((f: string) => path.basename(f));
  assert.strictEqual(new Set(names).size, names.length, 'the machine files have names of their own');
  assert.deepStrictEqual(names, ['site.feature'], 'the first feature of an app goes beside the functions');
});

test('every command finds the workspace by itself, names its folder, and sources its args from where the installer puts them', () => {
  for (const f of manifest.commands.files) {
    const src = read(f);
    assert.match(src, /^#!\/usr\/bin\/env bash/, `${f} is a bash script`);
    assert.match(src, /WORKSPACE_SCRIPTS="\$\{WORKSPACE_SCRIPTS:-\$\(cd "\$\(dirname "\$\{BASH_SOURCE\[0\]\}"\)\/\.\.\/core\/scripts" && pwd\)\}"/, `${f} locates the tooling from its own path`);
    assert.match(src, /workspace\.__WORKSPACE__\.settings\.yml/, `${f} loads the settings of the folder it is installed into`);
    assert.match(src, /source \$\{WORKSPACE_SCRIPTS\}\/plugins\/stirling-pdf\/args\/arg-[a-z-]+\.sh \|\| exit 1 ;/, `${f} reads its arguments from the plugin's args`);
    assert.match(src, /^distribution_name="stirling-pdf";$/m, `${f}: the user list of the core's tools is stirling-pdf`);
    const last = src.trim().split('\n').pop() as string;
    assert.match(read('scripts/functions/fun-stirling-pdf.sh'), new RegExp(`^function ${last.replace(/ ;$/, '')}\\(\\)`, 'm'), `${f} ends by calling a function the plugin defines`);
  }
  assert.match(read('commands/cmd-stirling-pdf-project.sh'), /^# workspace-name: Stirling-PDF/m, 'the builder carries the name the Build list shows');
  assert.doesNotMatch(read('commands/cmd-tools-stirling-pdf-cli.sh'), /^# workspace-name:/m, 'a tool is not a builder');
});

test('every shell script parses', () => {
  for (const f of [...manifest.commands.files, ...manifest.scripts.functions, ...manifest.scripts.args]) {
    const r = spawnSync('bash', ['-n', path.join(PKG, f)], { encoding: 'utf8' });
    assert.strictEqual(r.status, 0, `${f}: ${r.stderr}`);
  }
});

test('the claim file is the plugin\'s own name, and is a real overlay of the container tool', () => {
  const src = read('scripts/functions/fun-stirling-pdf.sh');
  assert.match(src, /\.ddev\/config\.stirling-pdf\.yaml/, 'the file the core reads as the plugin\'s claim (#490): config.<plugin>.yaml');
  assert.match(src, /^web_environment:\n  - STIRLING_PDF_URL=http:\/\/stirlingpdf:8080$/m, 'the claim tells the web container where the app answers');
  assert.match(src, /^function set_stirling_pdf_users\(\) \{\n  users=\(\);\n\}/m, 'the claim names a plugin with a user list, empty: this edition has no accounts');
  for (const fn of ['set', 'add', 'cancel']) {
    assert.match(src, new RegExp(`^function ${fn}_stirling-pdf_users\\(\\) \\{ ${fn}_stirling_pdf_users "\\$@" ; \\}$`, 'm'), `the core asks for ${fn}_stirling-pdf_users, by the plugin's name`);
  }
  assert.doesNotMatch(src, /^function testing_configure_stirling-pdf\(/m, 'the core runs every testing_configure_* function: a second name would run the hook twice');
});

test('the app is the ultra-lite edition with no login, sends nothing out, and every container is capped', () => {
  const src = read('scripts/functions/fun-stirling-pdf.sh');
  assert.match(src, /image: stirlingtools\/stirling-pdf:\$\{STIRLING_PDF_VERSION\}-ultra-lite/, 'the official ultra-lite image, built without the proprietary features');
  assert.match(src, /SECURITY_ENABLELOGIN: "false"/, 'no login');
  assert.match(src, /DISABLE_ADDITIONAL_FEATURES: "true"/, 'no additional (proprietary) features');
  for (const off of ['SYSTEM_ENABLEANALYTICS', 'SYSTEM_ENABLEPOSTHOG', 'SYSTEM_ENABLESCARF', 'SYSTEM_SHOWUPDATE', 'SYSTEM_ENABLEURLTOPDF']) {
    assert.match(src, new RegExp(`${off}: "false"`), `${off} is off`);
  }
  assert.doesNotMatch(src, /LICENSE_KEY|PREMIUM_KEY|premium/i, 'no licence key, ever');
  assert.doesNotMatch(src, /docker\.sock:/, 'the host\'s Docker socket is never mounted');
  assert.strictEqual((src.match(/mem_limit: 1g/g) || []).length, 2, 'web and the app are each capped at 1 GB');
  assert.match(src, /memswap_limit: 1g/, 'the app does not swap past its cap');
  assert.doesNotMatch(src, /\n\s+ports:/, 'nothing is published on the host: the router reaches the app through the web container');
});

test('the functions carry the names the core\'s tools look for', () => {
  const src = read('scripts/functions/fun-stirling-pdf.sh');
  for (const fn of ['set_stirling_pdf_users', 'add_stirling_pdf_users', 'cancel_stirling_pdf_users', 'testing_configure_stirling_pdf', 'stirling_pdf_build', 'stirling_pdf_cli_tool']) {
    assert.match(src, new RegExp(`^function ${fn}\\(\\) \\{`, 'm'), `${fn} is defined`);
  }
  assert.match(src, /--project-type=php --docroot=public --webserver-type=nginx-fpm/, 'nginx in the web container, in front of the app');
  assert.match(src, /--nodejs-version=\$\(ddev_nodejs_version\)/, 'the project carries the Node.js of the workspace rule');
  assert.match(src, /--omit-containers=db/, 'no database container');
  assert.doesNotMatch(src, /ddev stop -y/, 'ddev stop takes no -y');
});

test('the help of --api says it takes a path, and shows one', () => {
  assert.match(read('scripts/args/arg-stirling-pdf-cli.sh'), /Read a path of the app\\'s API \(under \/api\) and print the answer\. Example: --api \/v1\/info\/status/);
  assert.ok(read('README.md').includes('--api /v1/info/status'), 'the README shows it');
  assert.ok(read('ai/agents/stirling-pdf-site-builder.md').includes('--api /v1/info/status'), 'the site-builder agent shows it');
});

test('each agent is a definition the AI Agents folder can list: named after its file, described, on the fable model', () => {
  for (const f of manifest.ai.agents) {
    const src = read(f);
    const head = src.split('\n---\n')[0];
    assert.match(head, /^---\n/, `${f} opens with frontmatter`);
    assert.match(head, new RegExp(`^name: ${path.basename(f, '.md')}$`, 'm'));
    assert.match(head, /^description: .{80,}$/m, `${f} says when to use it`);
    assert.match(head, /^model: fable$/m);
    assert.match(head, /^tools:\n(  - \S+\n?)+/m);
    assert.match(src, /cmd-tools-testing\.sh|cmd-stirling-pdf-project\.sh/, `${f} names the plugin's commands`);
  }
  const tester = read('ai/agents/stirling-pdf-tester.md');
  assert.match(tester, /A suite keeps nothing on the server/);
  assert.match(tester, /No platform name in a step phrase/);
  assert.match(tester, /Playwright MCP browser first/);
});

test('register() adds the assistant context and nothing else', () => {
  const calls: string[] = [];
  const api: any = { name: 'stirling-pdf', addAssistantContext: (fn: () => string) => calls.push(fn()) };
  register(api);
  assert.strictEqual(calls.length, 1);
  assert.strictEqual(calls[0], assistantContext());
  for (const c of COMMANDS) assert.ok(calls[0].includes(c), `the assistant is told about ${c}`);
  for (const a of AGENTS) assert.ok(calls[0].includes(a), `the assistant is told about ${a}`);
});

test('the docs say container-based, name only what ships, and carry no personal value', () => {
  const docs = ['README.md', ...manifest.ai.agents, 'scripts/functions/fun-stirling-pdf.sh'];
  for (const f of docs) {
    const src = read(f);
    assert.doesNotMatch(src, /DDEV-only/i, `${f}: the workspace is container-based, DDEV by default`);
    assert.doesNotMatch(src, /\/home\/(?!YOUR_USER)[a-z]/, `${f} carries no personal path`);
    const mails = src.match(/[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\.[a-z]{2,}/g) || [];
    for (const m of mails) assert.match(m, /@example\.(com|org)$/, `${f}: ${m} is not an example address`);
  }
  for (const c of COMMANDS) assert.ok(read('README.md').includes(c), `the README lists ${c}`);
});
