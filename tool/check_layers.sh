#!/usr/bin/env bash
set -e

echo "Checking layer boundaries..."

if grep -rn "features/" lib/core/; then
  echo "ERROR: lib/core/ must not import from lib/features/"
  exit 1
fi

if grep -rn "package:flutter/material.dart" lib/core/api/ lib/core/storage/ lib/features/*/data/ lib/features/*/domain/ 2>/dev/null; then
  echo "ERROR: data/domain/core layers must not import flutter/material.dart"
  exit 1
fi

echo "Layer check passed!"
