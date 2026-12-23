#!/bin/sh
# Build dist/codesys-wago.skill from the files tracked by git.
# references/local/ is ignored by git, so private pins and documentation cannot get in.
set -e
cd "$(dirname "$0")/.."
git add skills/codesys-wago
rm -f dist/codesys-wago.skill
git archive --format=zip --prefix=codesys-wago/ -o dist/codesys-wago.skill "$(git write-tree):skills/codesys-wago"
unzip -l dist/codesys-wago.skill | tail -1
