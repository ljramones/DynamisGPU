#!/bin/sh
# Build, test, install locally, and stage a downloadable Maven repository.
# The inherited Central release profile is explicitly disabled.
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo"
version=$(python3 -c 'import xml.etree.ElementTree as E; print(E.parse("pom.xml").getroot().find("{*}version").text)')
repository="$repo/target/release/repository"
# The metal-hardware and vulkan-hardware suites open the GPU: they wait for the shared GPU lock like every GPU command
# (a caller already holding it passes its descriptor down, and the wrapper reuses it).
python3 scripts/with-benchmark-lock.py -- mvn -P'!release,metal-native,metal-hardware,vulkan-hardware' clean deploy \
  -DdeployAtEnd=true "-DaltDeploymentRepository=github-release::file://$repository" "$@"
python3 scripts/package-release.py "$version" "$repository"
