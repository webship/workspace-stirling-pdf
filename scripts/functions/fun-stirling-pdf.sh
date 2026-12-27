#!/usr/bin/env bash

# Stirling-PDF for the Webship Workspace: make the web PDF toolkit (from its official ultra-lite image) in a project of
# its own, with the web app and its API at the project's address; read its status, its API, the operations it offers,
# its log and what it holds; and wire its step pack into the testing setup.
#
# Placed by `plugins.sh --install stirling-pdf` in core/scripts/plugins/stirling-pdf/functions/, where bootstrap
# sources it after the core's own functions. Everything runs in the project's containers (DDEV by default), never on
# the host:
#   web          nginx, sending the project's address to the app;
#   stirlingpdf  the app, from the official ultra-lite image, its settings in a volume of the project.
# The ultra-lite image is built without the additional (proprietary) features: no login, no accounts, no server-side
# file storage. Files a person adds stay in the browser. Analytics and the update check are off. Each container is
# capped at 1 GB.
#
# DDEV has no project type for it, so a project is recognised by a file (.ddev/config.stirling-pdf.yaml, written by
# the builder), and four names are the ones the core's tools look for (the core asks for the user tools by the plugin's
# name, with its dash or with an underscore, so each has both; it runs every testing_configure_* function, so that one
# has one name only):
#   set_stirling_pdf_users          the default accounts: none, this edition has no accounts
#   add_stirling_pdf_users          nothing to add
#   cancel_stirling_pdf_users       nothing to remove
#   testing_configure_stirling_pdf  the step pack in the testing stack (cmd-tools-testing.sh <project>)

# The step pack the toolkit is tested with and the release line it is required at.
readonly STIRLING_PDF_STEPS_PACKAGE='@webship-js/stirling-pdf-steps';
readonly STIRLING_PDF_STEPS_VERSION='^2.0.0';

# The release of the app's image (its ultra-lite tag: <release>-ultra-lite).
readonly STIRLING_PDF_VERSION="${STIRLING_PDF_VERSION:-3.6.2}";

# This edition has no accounts: the app is opened without signing in.
function set_stirling_pdf_users() {
  users=();
}
function set_stirling-pdf_users() { set_stirling_pdf_users "$@" ; }

function add_stirling_pdf_users() {
  echo "This edition of Stirling-PDF has no accounts (no login), so there are none to add." ;
}
function add_stirling-pdf_users() { add_stirling_pdf_users "$@" ; }

function cancel_stirling_pdf_users() {
  echo "This edition of Stirling-PDF has no accounts (no login), so there are none to remove." ;
}
function cancel_stirling-pdf_users() { cancel_stirling_pdf_users "$@" ; }

# Is this folder a Stirling-PDF project? The builder leaves .ddev/config.stirling-pdf.yaml in it.
function stirling_pdf_is_project() {
  [ -f "${1}/.ddev/config.stirling-pdf.yaml" ] ;
}

# Go to the project a tool was asked about, or say why not.
function stirling_pdf_enter_project() {
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}";
  if [ ! -d "${project_path}" ] ; then
    echo "No project ${PROJECT_NAME} in ${WORKSPACE_ROOT}/${doc_name}." ;
    return 1 ;
  fi
  if ! stirling_pdf_is_project "${project_path}" ; then
    echo "${doc_name}/${PROJECT_NAME} is not a Stirling-PDF project (it has no .ddev/config.stirling-pdf.yaml)." ;
    return 1 ;
  fi
  cd "${project_path}" || return 1 ;
}

# The files the container tool is told about the project: the app as a service, nginx in front of it, the memory caps,
# and the plugin's claim on the project. $2 is "yes" for the step pack's test settings (English only, the size limit
# of an upload).
function stirling_pdf_write_ddev_config() {
  local project_path="$1" install="$2" langs ;
  if [ "${install}" == 'yes' ] ; then langs='en_GB,en_US' ; else langs='' ; fi
  mkdir -p "${project_path}/.ddev/nginx_full" "${project_path}/public" || return 1 ;
  cat > "${project_path}/.ddev/config.stirling-pdf.yaml" <<YAMLEOF
# Stirling-PDF in this project. Written by the Stirling-PDF builder of the workspace; build again rather than editing
# by hand. The web container serves no files of its own: its nginx sends the project's address to the app (the
# "stirlingpdf" service, .ddev/docker-compose.stirling-pdf.yaml). STIRLING_PDF_URL is where the app answers inside the
# project.
web_environment:
  - STIRLING_PDF_URL=http://stirlingpdf:8080
YAMLEOF
  cat > "${project_path}/.ddev/docker-compose.stirling-pdf.yaml" <<YAMLEOF
# Written by the Stirling-PDF builder of the workspace.
#   stirlingpdf  the app, from its official ultra-lite image (one Java process: the web app and its API on port 8080,
#                the project's network only; nginx sends the project's address to it). Built without the additional
#                (proprietary) features: no login, no accounts, no server-side file storage. Analytics, the update
#                check and URL-to-PDF are off. Its settings live in a volume of the project; the Java heap follows the
#                memory cap.
services:
  web:
    mem_limit: 1g
  stirlingpdf:
    image: stirlingtools/stirling-pdf:${STIRLING_PDF_VERSION}-ultra-lite
    container_name: ddev-\${DDEV_SITENAME}-stirlingpdf
    restart: "no"
    environment:
      SECURITY_ENABLELOGIN: "false"
      DISABLE_ADDITIONAL_FEATURES: "true"
      SYSTEM_ENABLEANALYTICS: "false"
      SYSTEM_ENABLEPOSTHOG: "false"
      SYSTEM_ENABLESCARF: "false"
      SYSTEM_SHOWUPDATE: "false"
      SYSTEM_ENABLEURLTOPDF: "false"
      SYSTEM_DEFAULTLOCALE: "en-US"
      SYSTEM_MAXFILESIZE: "50"
      LANGS: "${langs}"
    expose:
      - "8080"
    mem_limit: 1g
    memswap_limit: 1g
    labels:
      com.ddev.site-name: \${DDEV_SITENAME}
      com.ddev.approot: \${DDEV_APPROOT}
    volumes:
      - app-configs:/configs
volumes:
  app-configs:
YAMLEOF
  cat > "${project_path}/.ddev/nginx_full/nginx-site.conf" <<'NGINXEOF'
# Written by the Stirling-PDF builder of the workspace. Every request goes to the app (the "stirlingpdf" service, its
# plain HTTP port 8080): its web app and its API. DDEV's router ends HTTPS and forwards plain HTTP here, so the app is
# told the scheme the router forwarded. Uploads up to 64 MB pass (the app's own limit is 50 MB).
map $http_x_forwarded_proto $forwarded_scheme {
    default $http_x_forwarded_proto;
    ''      $scheme;
}
map $http_upgrade $connection_upgrade {
    default upgrade;
    ''      close;
}
server {
    listen 80 default_server;
    listen 443 ssl default_server;
    ssl_certificate /etc/ssl/certs/master.crt;
    ssl_certificate_key /etc/ssl/certs/master.key;
    include /etc/nginx/monitoring.conf;
    error_log /dev/stdout info;
    access_log /var/log/nginx/access.log;
    client_max_body_size 64m;
    location / {
        resolver 127.0.0.11 valid=10s ipv6=off;
        set $app http://stirlingpdf:8080;
        proxy_pass $app;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-Proto $forwarded_scheme;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-For $remote_addr;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection $connection_upgrade;
        proxy_http_version 1.1;
        proxy_request_buffering off;
        proxy_read_timeout 300;
    }
}
NGINXEOF
  printf '%s\n' '<!doctype html><title>PDF toolkit</title><p>Every request of this project goes to the PDF toolkit.</p>' > "${project_path}/public/index.html" ;
}

# A command in the web container, or in the app's, with stdin closed: an open stdin pipe keeps some tools waiting for
# input when a builder runs in the background.
function stirling_pdf_web() { ddev exec "$*" < /dev/null ; }
function stirling_pdf_app() { ddev exec -s stirlingpdf "$*" < /dev/null ; }

# A path of the app's API (under /api), read from the web container (the app is not published on the host).
function stirling_pdf_api() {
  stirling_pdf_web "curl -fsS --max-time 30 'http://stirlingpdf:8080/api${1}'" ;
}

function stirling_pdf_json() { python3 -c "import json,sys; d=json.load(sys.stdin); $1" ; }

# Wait until the app says it is UP in the project: curl asks again every two seconds until it answers, for up to
# plugin_stirling_pdf_wait seconds (core/config/plugin.stirling-pdf.settings.yml, 240 by default).
function stirling_pdf_wait() {
  local limit="${plugin_stirling_pdf_wait:-240}" ;
  [[ "${limit}" =~ ^[1-9][0-9]*$ ]] || limit=240 ;
  if stirling_pdf_web "curl -fsS --retry ${limit} --retry-delay 2 --retry-all-errors --retry-max-time ${limit} --max-time 30 'http://stirlingpdf:8080/api/v1/info/status'" 2>/dev/null | grep -q '"UP"' ; then
    return 0 ;
  fi
  echo "The app did not answer UP within ${limit} s; the last lines of its log:" ;
  ddev logs -s stirlingpdf --tail 20 < /dev/null 2>&1 | tail -20 ;
  return 1 ;
}

# The release of the app, from its own API.
function stirling_pdf_release() {
  stirling_pdf_api /v1/info/status 2>/dev/null | stirling_pdf_json 'print(d.get("version","unknown"))' 2>/dev/null || echo 'not answering' ;
}

# Were the step pack's test settings given (--install)? The app then has English only.
function stirling_pdf_is_installed() {
  grep -q 'LANGS: "en_GB,en_US"' "${1:-.}/.ddev/docker-compose.stirling-pdf.yaml" 2>/dev/null ;
}

# Build a Stirling-PDF project from nothing: the containers, and with --install the step pack's test settings.
function stirling_pdf_build() {
  trim_project_name ;
  if ! [[ "${PROJECT_NAME}" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?$ ]] ; then
    echo "The project name \"${PROJECT_NAME}\" must be small letters, digits and dashes: it is the host name of the site." ;
    exit 1 ;
  fi
  local project_path="${WORKSPACE_ROOT}/${doc_name}/${PROJECT_NAME}" ;

  cd ${WORKSPACE_ROOT}/${doc_name} || exit 1 ;

  stirling_pdf_ddev_locked drop_database ;
  rm -rf "${PROJECT_NAME}" ;
  mkdir -p "${PROJECT_NAME}" ;
  cd "${project_path}" || exit 1 ;

  # nginx in the web container (in front of the app), no database container.
  stirling_pdf_ddev_locked ddev config --project-type=php --docroot=public --webserver-type=nginx-fpm --project-name=${PROJECT_NAME} \
    --omit-containers=db --nodejs-version=$(ddev_nodejs_version) < /dev/null || exit 1 ;
  stirling_pdf_write_ddev_config "${project_path}" "${INSTALL}" || exit 1 ;
  stirling_pdf_ddev_locked ddev_up start -y || exit 1 ;
  stirling_pdf_wait || exit 1 ;

  if [ "${INSTALL}" == 'yes' ] ; then
    echo "  the test settings of ${STIRLING_PDF_STEPS_PACKAGE}: English only; the pack's own PDF files ship with the pack" ;
  fi
  if [ "${ADD_USERS}" == 'yes' ] ; then
    add_stirling_pdf_users ;
  fi
  echo "${doc_name} ${PROJECT_NAME} has been built: Stirling-PDF $(stirling_pdf_release) (ultra-lite, no login)." ;
  echo "Go to https://${PROJECT_NAME}.ddev.site (no sign-in: this edition has no accounts)" ;

  if [ "${LAUNCH}" == 'yes' ] ; then
    ddev launch ;
  fi

  cd ${WORKSPACE_ROOT}/${doc_name};
}

# What the server holds that a test run could change, one line each, to compare test runs.
function stirling_pdf_counts() {
  stirling_pdf_api /v1/info/status | stirling_pdf_json 'print("status: %s %s" % (d.get("status"), d.get("version")))' || return 1 ;
  stirling_pdf_api /v1/config/endpoints-availability | stirling_pdf_json '
off = sorted(k for k, v in d.items() if not v.get("enabled"))
print("operations: %d offered, %d not offered: %s" % (len(d) - len(off), len(off), " ".join(off)))' || return 1 ;
  stirling_pdf_app 'cd /configs && sha256sum settings.yml custom_settings.yml | sed "s#  # #" | sed "s#^#settings: #"' ;
  stirling_pdf_app 'printf "stored files: %s\n" "$(find /storage -type f 2> /dev/null | wc -l)"' ;
}

# The operations the server does not offer, with the reason it gives.
function stirling_pdf_unavailable() {
  stirling_pdf_api /v1/config/endpoints-availability | stirling_pdf_json '
off = sorted((k, v.get("reason") or "") for k, v in d.items() if not v.get("enabled"))
print("\n".join("%-28s %s" % (k, r) for k, r in off) or "Every operation is offered.")' ;
}

# What cmd-tools-stirling-pdf-cli.sh does: the first of --api, --unavailable, --restart, --logs, --counts that was
# asked for; with none of them, what the app is.
function stirling_pdf_cli_tool() {
  trim_project_name ;
  stirling_pdf_enter_project || exit 1 ;

  if ! ddev describe -j 2>/dev/null | grep -q '"status":"running"' ; then
    stirling_pdf_ddev_locked ddev start -y < /dev/null || exit 1 ;
  fi

  if [ ! "${API}" == '_none_' ] ; then
    if ! [[ "${API}" =~ ^/[A-Za-z0-9/_.?=\&%-]*$ ]] ; then
      echo "--api takes a path of the app's API, such as /v1/info/status." ;
      exit 1 ;
    fi
    stirling_pdf_api "${API}" ;
    exit $? ;
  fi

  if [ "${UNAVAILABLE}" == 'yes' ] ; then
    stirling_pdf_unavailable || exit 1 ;
  elif [ "${RESTART}" == 'yes' ] ; then
    stirling_pdf_ddev_locked ddev restart < /dev/null || exit 1 ;
    stirling_pdf_wait || exit 1 ;
    echo "Stirling-PDF $(stirling_pdf_release): served again at https://${PROJECT_NAME}.ddev.site" ;
  elif [ "${LOGS}" == 'yes' ] ; then
    ddev logs -s stirlingpdf --tail 100 < /dev/null ;
  elif [ "${COUNTS}" == 'yes' ] ; then
    stirling_pdf_counts || exit 1 ;
  else
    echo "${doc_name}/${PROJECT_NAME}: Stirling-PDF $(stirling_pdf_release) (ultra-lite, no login) at https://${PROJECT_NAME}.ddev.site" ;
    if stirling_pdf_is_installed . ; then echo "Test settings: ${STIRLING_PDF_STEPS_PACKAGE}" ; else echo "Test settings: none (build again with --install)" ; fi
    echo "Holds:" ;
    stirling_pdf_counts ;
  fi
  cd ${WORKSPACE_ROOT}/${doc_name};
}

# The step pack in the testing stack of a Stirling-PDF project. The core's testing_configure calls this in the project
# folder once webship-js is scaffolded and before the dependencies are installed; for a project that is not
# Stirling-PDF it changes nothing.
#
# It adds the pack to package.json, lists its step definitions in cucumber.js after webship-js's own, gives
# cucumber.js the tags that keep the pack's assertions that must fail out of a normal run, the pack's settings (how
# long a tool's run may take), the console noise this edition causes, and the address of the app, and writes a first
# feature when the project has none of its own. Every part is skipped when it is already there, so a second run adds
# what the first missed and never resets a suite. The suite lives in tests/ of the project.
function testing_configure_stirling_pdf() {
  local project_path="$1";
  stirling_pdf_is_project "${project_path}" || return 0 ;
  if [ ! -f "${project_path}/cucumber.js" ] || [ ! -f "${project_path}/package.json" ] ; then
    echo "  Stirling-PDF: cucumber.js is not here yet — run the testing setup again once webship-js is scaffolded." ;
    return 1 ;
  fi

  echo "Adding the Stirling-PDF step pack (${STIRLING_PDF_STEPS_PACKAGE} ${STIRLING_PDF_STEPS_VERSION}).";
  local site_name ;
  site_name="$(sed -n 's/^name:[[:space:]]*"\{0,1\}\([A-Za-z0-9._-]*\)"\{0,1\}[[:space:]]*$/\1/p' "${project_path}/.ddev/config.yaml" | head -n 1)" ;

  python3 - "${project_path}" "${STIRLING_PDF_STEPS_PACKAGE}" "${STIRLING_PDF_STEPS_VERSION}" "https://${site_name:-${PROJECT_NAME}}.ddev.site" <<'PYEOF' || return 1
import json, re, sys

project, pack, version, address = sys.argv[1:5]

# package.json: the pack as a dev dependency, at the release line this plugin was proven on.
pkg_file = project + '/package.json'
pkg = json.load(open(pkg_file))
if pack not in pkg.get('dependencies', {}) and pack not in pkg.get('devDependencies', {}):
    pkg.setdefault('devDependencies', {})[pack] = version
    open(pkg_file, 'w').write(json.dumps(pkg, indent=2) + '\n')
    print('  package.json: %s %s' % (pack, version))

cucumber_file = project + '/cucumber.js'
src = open(cucumber_file).read()
before = src

if ('node_modules/%s/' % pack) not in src:
    line = "'node_modules/%s/tests/step-definitions/**/*.js'," % pack
    core = re.search(r"^([ \t]*)'node_modules/webship-js/tests/step-definitions/[^']*',.*$", src, re.M)
    opening = re.search(r"^([ \t]*)require:[ \t]*\[[ \t]*$", src, re.M)
    if core:
        src = src[:core.end()] + '\n' + core.group(1) + line + src[core.end():]
    elif opening:
        src = src[:opening.end()] + '\n' + opening.group(1) + '  ' + line + src[opening.end():]
    else:
        sys.exit("  cucumber.js has no require list this can add to. Add this line to it:\n    " + line)
    print('  cucumber.js: the step definitions of %s' % pack)

if not re.search(r"^[ \t]*tags:", src, re.M):
    default = re.search(r"^([ \t]*)default:[ \t]*\{[ \t]*$", src, re.M)
    if default:
        pad = default.group(1) + '  '
        block = [
            pad + "// The pack's assertions that must fail are no part of a normal run.",
            pad + "tags: process.env.CUCUMBER_TAGS || 'not @wip and not @must-fail',",
        ]
        src = src[:default.end()] + '\n' + '\n'.join(block) + src[default.end():]
        print('  cucumber.js: the tags that keep the assertions that must fail out of a normal run')

world = re.search(r"^([ \t]*)worldParameters:[ \t]*\{[ \t]*$", src, re.M)
if not world:
    sys.exit("  cucumber.js has no worldParameters block to add the pack's settings to.")
pad = world.group(1) + '  '
if not re.search(r"^[ \t]*pdfTools:[ \t]*\{", src, re.M):
    block = [
        pad + "// The settings of the PDF tools steps: how long a step waits for a tool's run (PDF_TOOLS_RUN_WAIT wins).",
        pad + "pdfTools: { runWait: Number(process.env.PDF_TOOLS_RUN_WAIT) || 40000 },",
    ]
    src = src[:world.end()] + '\n' + '\n'.join(block) + src[world.end():]
    print('  cucumber.js: the settings of the PDF tools steps')

# The console noise of this edition: the app asks for a few things it does not have (404), and a damaged file is
# logged as an error besides the message the app shows.
noise = 'Failed to load resource|status of 404|damaged|processFiles|Invalid PDF|PDF header|InvalidPDFException'
if noise not in src:
    js = re.search(r"^([ \t]*)javascript:[ \t]*\{(.*)\},[ \t]*$", src, re.M)
    if js and 'ignore:' not in js.group(2):
        line = re.sub(r"\s*\},[ \t]*$", ", ignore: '%s' }," % noise, js.group(0))
        src = src[:js.start()] + line + src[js.end():]
        print('  cucumber.js: the console noise of this edition is ignored')
    elif not js:
        block = [
            pad + "// The app asks for a few things this edition does not have (404); a damaged file is logged as an error.",
            pad + "javascript: { mode: process.env.WEBSHIP_JS_ERROR_MODE || 'warn', levels: ['error'], ignore: '%s' }," % noise,
        ]
        src = src[:world.end()] + '\n' + '\n'.join(block) + src[world.end():]
        print('  cucumber.js: the console noise of this edition is ignored')

# The address the suite opens when LAUNCH_URL is not set: the placeholder of the scaffold becomes the site's.
placeholder = "process.env.LAUNCH_URL || 'http://localhost:8080'"
if placeholder in src:
    src = src.replace(placeholder, "process.env.LAUNCH_URL || '%s'" % address)
    print('  cucumber.js: the address of the app (%s)' % address)

if src != before:
    open(cucumber_file, 'w').write(src)
PYEOF

  # A first feature, when the project has none for the app yet.
  local feature="${WORKSPACE_SCRIPTS}/plugins/stirling-pdf/site.feature" ;
  if [ -f "${feature}" ] && [ ! -f "${project_path}/tests/features/site.feature" ] ; then
    mkdir -p "${project_path}/tests/features" && cp "${feature}" "${project_path}/tests/features/site.feature" \
      && echo "  tests/features/site.feature: a first feature for the tools list, a merge and the server's status" ;
  fi
}

# One ddev config, start, restart or delete at a time on this machine: each one can recreate DDEV's shared router,
# and two at once can leave it removed, taking every *.ddev.site address down. The lock is the one the dashboard and
# the core's ddev wrapper hold (WORKSPACE_DDEV_LOCK names another file); a caller that holds it already says so with
# DDEV_ROUTER_LOCK_HELD, and then it is not taken again. The wait for it is plugin_stirling_pdf_lock_wait seconds
# (core/config/plugin.stirling-pdf.settings.yml, 1800 by default). With no flock on the machine the command runs as before.
function stirling_pdf_ddev_locked() {
  local lock="${WORKSPACE_DDEV_LOCK:-${WORKSPACE_ROOT}/.ddev-router.lock}" wait="${plugin_stirling_pdf_lock_wait:-1800}" fd rc ;
  [[ "${wait}" =~ ^[0-9]+$ ]] || wait=1800 ;
  if [ -n "${DDEV_ROUTER_LOCK_HELD:-}" ] || ! command -v flock > /dev/null 2>&1 || ! { exec {fd}>> "${lock}" ; } 2> /dev/null ; then
    "$@" ;
    return $? ;
  fi
  if ! flock -x -n "${fd}" ; then
    echo "Waiting for another ddev config or start on this machine to finish (${lock})." ;
    if ! flock -x -w "${wait}" "${fd}" ; then
      exec {fd}>&- ;
      echo "The ddev lock ${lock} was not free after ${wait} s." ;
      return 1 ;
    fi
  fi
  ( exec {fd}>&- ; export DDEV_ROUTER_LOCK_HELD=1 ; "$@" ) ;
  rc=$? ;
  exec {fd}>&- ;
  return ${rc} ;
}
