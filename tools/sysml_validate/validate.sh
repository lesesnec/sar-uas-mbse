#!/usr/bin/env bash
# Validate model/*.sysml with the OMG SysML v2 Pilot Implementation.
# Downloads the pilot kernel (conda-forge package jupyter-sysml-kernel) once into .cache/.
set -euo pipefail
VERSION="${SYSML_PILOT_VERSION:-0.64.0}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
CACHE="$ROOT/.cache/sysml-$VERSION"
KDIR="$CACHE/share/jupyter/kernels/sysml"
JAR="$KDIR/jupyter-sysml-kernel-$VERSION-all.jar"

if [[ ! -f "$JAR" ]]; then
  mkdir -p "$CACHE"
  echo "Downloading SysML v2 pilot implementation $VERSION ..."
  curl -fsSL -o "$CACHE/pkg.conda" \
    "https://conda.anaconda.org/conda-forge/noarch/jupyter-sysml-kernel-$VERSION-pyhd8ed1ab_0.conda"
  python3 "$HERE/extract_conda.py" "$CACHE/pkg.conda" "$CACHE"
fi

BUILD="$CACHE/classes"
mkdir -p "$BUILD"
javac -cp "$JAR" -d "$BUILD" "$HERE/Validate.java"
java -cp "$JAR:$BUILD" Validate "$KDIR/sysml.library" "$ROOT"/model/*.sysml 2>&1 \
  | grep -v -E '^Reading |log4j|JAVA_TOOL_OPTIONS|_JAVA_OPTIONS'
exit "${PIPESTATUS[0]}"
