#!/usr/bin/env bash

# workspace-name: Stirling-PDF (the web PDF toolkit, no login)

# Installed by the Stirling-PDF plugin (plugins.sh --install stirling-pdf); __WORKSPACE__ is the workspace it was
# installed into.
#
# Build the web PDF toolkit in a container: Stirling-PDF from its official ultra-lite image at
# https://<name>.ddev.site (its web app and its API), built without the additional (proprietary) features: no login,
# no accounts, no server-side file storage; analytics and the update check off; each container capped at 1 GB. With
# --install the test settings of the step pack (English only).

# Bootstrap.
# Find the workspace tooling from this script, so a fresh clone needs no setup.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

# Distribution.
distribution_name="stirling-pdf";
distribution_title="Stirling-PDF";
distribution_webroot="public";

ARGPARSE_DESCRIPTION="Build a ${distribution_title} PDF toolkit in __WORKSPACE__"
# The args file comes with the plugin: core/scripts/plugins/stirling-pdf/ is where plugins.sh --install puts it.
source ${WORKSPACE_SCRIPTS}/plugins/stirling-pdf/args/arg-stirling-pdf.sh || exit 1 ;

shift $#;

stirling_pdf_build ;
