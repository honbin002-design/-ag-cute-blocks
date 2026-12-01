#!/usr/bin/env bash
set -euo pipefail

output=dist-test
mkdir -p "$output"
cp index.html manifest.webmanifest ./*.js ./*.css "$output"/
cp -R assets vendor "$output"/

# The existing Vercel project serves isolated TEST builds. GitHub Pages serves
# the tracked source directly, so these substitutions cannot affect PROD.
sed -i 's/agcb_prod_v1_/agcb_test_v104_/g' "$output"/*.js
sed -i "s/AG_RUNTIME_ENVIRONMENT='PROD'/AG_RUNTIME_ENVIRONMENT='TEST'/; s/runtimeEnvironment:'PROD'/runtimeEnvironment:'TEST'/; s/const release='\([^']*\)'/const release='\1 TEST'/" "$output/bootstrap-v0510.js"
sed -i -E 's/<title>AG Cute Blocks<\//<title>AG Cute Blocks TEST<\//; s/("ag-runtime-version" content="[^"]+|<small>V1\.[^<]+|const V="V1\.[^"]+)/\1 TEST/g' "$output/index.html"
grep -F "globalThis.AG_RUNTIME_ENVIRONMENT='TEST'" "$output/bootstrap-v0510.js" >/dev/null
if grep -q -E "agcb_prod_v1_|AGCB_BRIDGE_TOKEN|authToken\s*=\s*['\"][^'\"]{16,}" "$output"/*.js; then
  echo 'TEST artifact contains a PROD storage key or bridge credential.'
  exit 1
fi
