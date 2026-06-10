#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/../node-red"
npm install
npx node-red --userDir . flows_dashboard1_classic.json
