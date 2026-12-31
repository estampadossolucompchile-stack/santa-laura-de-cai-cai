#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
node --test tests/v1.2/*.test.mjs
