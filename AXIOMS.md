# First-ADE Axioms

This document defines the **formal org axioms** for repositories governed by First-ADE.
Every axiom is a testable invariant that MUST hold at all times. Violations cause CI failure.

Axioms are enforced by `scripts/validate_axioms.sh` and verified by `tests/axioms_test.sh`. The script checks the repository it runs in; the reusable action in `.github/actions/ade-axioms` runs the same script against any repository that calls it. Every axiom listed here has a corresponding block in the script, and every block in the script has an entry here; a mismatch between the two is itself a violation.

---

## A1: Required Files

> Every repository MUST contain `README.md` and `LICENSE` at the root. This repository MUST also contain `AXIOMS.md`.

**Rationale:** A README ensures discoverability and onboarding. A LICENSE ensures legal clarity for contributors and consumers.

**Validation:** Check that the files exist at the repository root.

---

## A8: Independence and License Holder

> `LICENSE` MUST be the MIT License with the copyright line `Copyright (c) <year> Brandon Fox`, and `README.md` MUST contain a section headed `## Independence` stating that the work is personal and represents no employer.

**Rationale:** Principles 1 and 5 (open by default; mine alone). A full MIT grant with a named human holder makes the terms of use unambiguous, and the Independence section makes the separation from any employer explicit on the surface a reader actually opens.

**Validation:** `LICENSE` contains `MIT License` and a line matching `^Copyright \(c\) [0-9]{4} Brandon Fox$`; `README.md` contains a line matching `^## Independence`.

---

## A9: README States What and Status

> The first line of `README.md` MUST be a level-one heading naming the project, and one of the next ten lines MUST begin with `> **Status:**` stating the project's real status.

**Rationale:** Principle 3 (honest code). A reader learns what the thing is and whether it is active, a design study, pre-release or archived before reading anything else; the status line is the one that is hardest to leave stale by accident because the check looks for it.

**Validation:** Line 1 matches `^# `; a line among lines 2–11 matches `^> \*\*Status:\*\*`.

---

## Replaced by Pre-commit & Rulesets

Checks formerly numbered A2–A7 moved to stock `pre-commit-hooks` and GitHub branch rulesets (see `brandon-fox/first-ade#191`):

| Former ID | Replaced By | Trade-off |
| --- | --- | --- |
| A2, A3 | `check-executables-have-shebangs` and `check-shebang-scripts-are-executable` (`pre-commit-hooks`) | Enforces agreement between shebang and executable bit; a `.sh` file with neither is intentionally allowed under the weaker stock guarantee. |
| A4 | `check-yaml` (`pre-commit-hooks`) and `actionlint` | Stock YAML + workflow validation. |
| A5 | GitHub ruleset: require status checks to pass before merging | Native platform enforcement. |
| A6 | `check-merge-conflict` (`pre-commit-hooks`) | Native stock hook. |
| A7 | GitHub ruleset: require signed commits on `main` | Verified against GitHub keys on merge rather than inspecting `gpgsig` in a shell script. |

---

## Adding New Axioms

To add a new axiom:

1. Define it in this document with an `A<N>:` identifier, a `MUST` statement, rationale, and validation method.
2. Implement the check in `scripts/validate_axioms.sh` under a header that names the same `A<N>`.
3. Add a scenario to `features/` and a test in `tests/axioms_test.sh` that verifies enforcement.
4. Run `./lib/bashunit tests/axioms_test.sh` to confirm.
