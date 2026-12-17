#!/usr/bin/env bash
set -eu
mkdir -p Sources/Domain
cp "$(dirname "$0")/files/ContextBudgeter.swift" Sources/Domain/
