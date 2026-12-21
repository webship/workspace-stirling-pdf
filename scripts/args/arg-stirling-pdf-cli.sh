#!/usr/bin/env bash

argparse "$@" <<ARGEOF || exit 1
parser.add_argument('PROJECT_NAME',
                    help='The Stirling-PDF project in this workspace.')
parser.add_argument('--api',
                    default="_none_",
                    help='Read a path of the app\'s API (under /api) and print the answer. Example: --api /v1/info/status')
parser.add_argument('--unavailable',
                    action='store_true',
                    default=False,
                    help='List the operations the server does not offer, with the reason it gives (a tool it lacks the means for).')
parser.add_argument('-r', '--restart',
                    action='store_true',
                    default=False,
                    help='Restart the project\'s containers (the app and nginx).')
parser.add_argument('--logs',
                    action='store_true',
                    default=False,
                    help='Show the end of the app\'s log.')
parser.add_argument('--counts',
                    action='store_true',
                    default=False,
                    help='Say what the server holds that a test run could change (its status and release, the operations it offers, its settings files, its file storage), to compare test runs.')
ARGEOF
