#!/usr/bin/env bash

# Installed by the Stirling-PDF plugin (plugins.sh --install stirling-pdf); __WORKSPACE__ is the workspace it was
# installed into.
#
# The tools of a Stirling-PDF site of this workspace, in its containers: what the app is, a path of its API, the
# operations it does not offer, a restart, its log, and what it holds that a test run could change.

# Bootstrap.
WORKSPACE_SCRIPTS="${WORKSPACE_SCRIPTS:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../core/scripts" && pwd)}";
source ${WORKSPACE_SCRIPTS}/bootstrap.sh || exit 1 ;

# Load workspace settings.
eval $(parse_yaml ${WORKSPACE_CONFIG}/workspace.__WORKSPACE__.settings.yml);

distribution_name="stirling-pdf";

ARGPARSE_DESCRIPTION="The tools of a Stirling-PDF site of __WORKSPACE__: status, its API, the operations it does not offer, a restart, the log, the counts"
source ${WORKSPACE_SCRIPTS}/plugins/stirling-pdf/args/arg-stirling-pdf-cli.sh || exit 1 ;

shift $#;

stirling_pdf_cli_tool ;
