#!/bin/bash

################################################################################
# ADE Axiom Validation Script
#
# Validates that a repository adheres to the First-ADE org axioms (see AXIOMS.md).
# Every block below names the axiom it enforces; AXIOMS.md must list the same
# set. A block without an entry, or an entry without a block, is a violation.
#
# Axioms enforced:
#   A1: Required files (README.md, LICENSE; AXIOMS.md in the .github repo)
#   A8: LICENSE is MIT with holder Brandon Fox; README has an Independence section
#   A9: README line 1 is a level-one heading; a Status line follows within 10 lines
#
# Usage: ./scripts/validate_axioms.sh
#        ADE_REPO_ROOT=/path/to/other/repo ./scripts/validate_axioms.sh
################################################################################

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SELF_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="${ADE_REPO_ROOT:-$SELF_ROOT}"
ERRORS=0

pass() { echo "  PASS: $1"; }
fail() { echo "  FAIL: $1"; ERRORS=$((ERRORS + 1)); }

echo "Starting ADE Axiom Validation in $REPO_ROOT"
echo ""

##############################################################################
# AXIOM 1: Required files must exist
##############################################################################
echo "--- A1: Required files ---"

REQUIRED="README.md LICENSE"
if [ "$REPO_ROOT" = "$SELF_ROOT" ]; then
  REQUIRED="$REQUIRED AXIOMS.md"
fi
for required_file in $REQUIRED; do
  if [ -f "$REPO_ROOT/$required_file" ]; then
    pass "$required_file exists"
  else
    fail "$required_file is missing"
  fi
done

##############################################################################
# AXIOM 8: LICENSE holder and Independence section
##############################################################################
echo ""
echo "--- A8: Independence and license holder ---"

if [ -f "$REPO_ROOT/LICENSE" ]; then
  if grep -q '^MIT License' "$REPO_ROOT/LICENSE" && grep -qE '^Copyright \(c\) [0-9]{4} Brandon Fox\s*$' "$REPO_ROOT/LICENSE"; then
    pass "LICENSE is MIT with holder Brandon Fox"
  else
    fail "LICENSE must be MIT with a line 'Copyright (c) <year> Brandon Fox'"
  fi
else
  fail "LICENSE missing (also A1)"
fi

if [ -f "$REPO_ROOT/README.md" ]; then
  if grep -qE '^## Independence' "$REPO_ROOT/README.md"; then
    pass "README.md has an Independence section"
  else
    fail "README.md is missing a '## Independence' section"
  fi
fi

##############################################################################
# AXIOM 9: README states what the project is and its status
##############################################################################
echo ""
echo "--- A9: README first line and status ---"

if [ -f "$REPO_ROOT/README.md" ]; then
  first=$(head -n 1 "$REPO_ROOT/README.md" | tr -d '\r')
  if echo "$first" | grep -qE '^# '; then
    pass "README.md line 1 is a level-one heading"
  else
    fail "README.md line 1 must be a level-one heading (got: '$first')"
  fi
  if sed -n '2,11p' "$REPO_ROOT/README.md" | tr -d '\r' | grep -qE '^> \*\*Status:\*\*'; then
    pass "README.md states a Status within the first 10 lines after the title"
  else
    fail "README.md must contain a line starting '> **Status:**' within lines 2-11"
  fi
fi

##############################################################################
# Summary
##############################################################################
echo ""
echo "======================================"
if [ "$ERRORS" -gt 0 ]; then
  echo "  VALIDATION FAILED: $ERRORS error(s)"
  echo "======================================"
  exit 1
else
  echo "  All ADE axioms validated successfully"
  echo "======================================"
  exit 0
fi
