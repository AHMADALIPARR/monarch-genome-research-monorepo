# Monarch local checks. make check-release is the strict release gate.
#
#   make check   run every check that can run here
#
# Tools are detected, never assumed. A missing tool is reported as SKIP,
# not hidden and not a pass. A runnable check that fails fails the build.
# Each package is checked with its real toolchain, by execution.

LEAN   := $(shell command -v lean 2>/dev/null || ls $(HOME)/.elan/bin/lean 2>/dev/null || echo "")
SWIPL  := $(shell command -v swipl 2>/dev/null || echo "")
PYTHON := $(shell command -v python3 2>/dev/null || echo "")
BQN    := $(shell command -v bqn 2>/dev/null || echo "")
CC     := $(shell command -v cc 2>/dev/null || command -v gcc 2>/dev/null || echo "")

LEAN_FILES := packages/hermetic-graph/lean/HermeticGraphBridge.lean \
              packages/genome-cognition/lean/GenomeCognitionBridge.lean \
              packages/nde-v10/lean/NearDeathCognition.lean

# packages/torus-chronology/lean/NewtonPyramidChronology.lean imports
# Mathlib, so it needs a lake project with Mathlib to typecheck. It is
# NOT covered by the plain-`lean` check below; see STATUS.md.

PL_FILES := packages/claims-corpus/src/monarch_claims.pl \
            packages/recovery/src/monarch_recovery.pl \
            packages/post-recovery/src/monarch_post_recovery.pl \
            packages/torus-chronology/src/monarch_historical_facts.pl \
            packages/torus-chronology/src/monarch_torus_analysis.pl \
            packages/genome-cognition/prolog/genome_cognition.pl \
            packages/genome-cognition/prolog/test_genome_cognition.pl \
            packages/nde-v10/prolog/nde_research.pl \
            packages/gcp-import-v11/gcp_observations.pl

.PHONY: check check-c check-lean check-prolog check-python check-bqn check-layout check-agda check-release clean check-geometry-cbqn check-orch-or check-stack check-fibonacci-entanglement check-array-scouts check-uiua-scouts bench-array-scouts

check: check-c check-lean check-prolog check-python check-bqn
	@echo "== make check: all runnable checks finished (SKIP lines above mark absent tools) =="

# C: the torus simulation compiles and runs, and writes its two output
# files. Use an isolated directory so an interrupted or concurrent run
# cannot reuse or overwrite another run's outputs.
check-c:
	@if [ -z "$(CC)" ]; then echo "SKIP check-c: no C compiler (cc/gcc) on PATH"; else \
	  set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' 0; \
	  $(CC) -O2 -std=c11 -Wall -Wextra -o "$$tmp/torus_sim_check" packages/torus-chronology/src/monarch_torus_sim.c -lm; \
	  (cd "$$tmp" && ./torus_sim_check > run.log); \
	  grep -q '^PASS: histogram entropy' "$$tmp/run.log"; \
	  diff "$$tmp/torus_entropy_metrics.csv" packages/torus-chronology/data/torus_entropy_metrics.csv; \
	  diff "$$tmp/torus_synthetic_trace.csv" packages/torus-chronology/data/torus_synthetic_trace.csv; \
	  echo "PASS check-c: regenerated torus trace and metrics"; \
	fi

# Lean 4: the three standalone files typecheck. They import nothing,
# so plain `lean` suffices (no Mathlib project needed).
check-lean:
	@if [ -z "$(LEAN)" ]; then echo "SKIP check-lean: no lean binary (PATH or ~/.elan/bin/lean)"; else \
	  for f in $(LEAN_FILES); do "$(LEAN)" "$$f" || exit 1; done; \
	  echo "PASS check-lean: 3 Lean files typecheck, 0 errors"; \
	fi

# SWI-Prolog: every .pl file consult-loads with no ERROR output (an
# undefined exported predicate is a failure, not a warning), the
# post-recovery and genome-cognition plunit suites pass, the GCP
# well_formed(0) goal succeeds, and the torus evidence predicates
# resolve against the historical facts (source_supported/1).
check-prolog:
	@if [ -z "$(SWIPL)" ]; then echo "SKIP check-prolog: no swipl on PATH"; else \
	  for f in $(PL_FILES); do \
	    out=$$("$(SWIPL)" -q -s "$$f" -g halt 2>&1); ec=$$?; \
	    if [ $$ec -ne 0 ]; then echo "FAIL check-prolog: $$f consult exit $$ec"; echo "$$out"; exit 1; fi; \
	    if echo "$$out" | grep -q 'ERROR'; then echo "FAIL check-prolog: $$f consult produced ERROR:"; echo "$$out" | grep 'ERROR' | head -5; exit 1; fi; \
	  done; \
	  echo "PASS check-prolog: 9 Prolog files consult-load, no ERROR"; \
	  (cd packages/post-recovery/src && "$(SWIPL)" -q -s test_monarch_post_recovery.pl -g run_tests -t halt) || exit 1; \
	  echo "PASS check-prolog: post-recovery plunit suite (10 tests)"; \
	  (cd packages/genome-cognition/prolog && "$(SWIPL)" -q -s test_genome_cognition.pl -g run_tests -t halt) || exit 1; \
	  echo "PASS check-prolog: genome-cognition plunit suite"; \
	  "$(SWIPL)" -q -s packages/gcp-import-v11/gcp_observations.pl -g "well_formed(0), halt" -t halt || exit 1; \
	  echo "PASS check-prolog: gcp well_formed(0)"; \
	  "$(SWIPL)" -q -s packages/torus-chronology/src/monarch_torus_analysis.pl -g "source_supported('S001'), halt" -t halt || exit 1; \
	  echo "PASS check-prolog: torus source_supported('S001') resolves against the facts"; \
	fi

# Python: the SPARQL suites run against the ontologies now in the repo
# (genome_stack.ttl, nde_extension.ttl, genome_cognition_v9.ttl).
# Needs rdflib.
check-python:
	@if [ -z "$(PYTHON)" ]; then echo "SKIP check-python: no python3 on PATH"; \
	elif ! "$(PYTHON)" -c "import rdflib" 2>/dev/null; then echo "SKIP check-python: rdflib not installed (pip install 'rdflib>=7')"; else \
	  "$(PYTHON)" packages/genome-stack/query.py list > /dev/null || exit 1; \
	  echo "PASS check-python: query.py lists SPARQL queries"; \
	  "$(PYTHON)" packages/genome-stack/test_queries.py > /dev/null || exit 1; \
	  echo "PASS check-python: genome-stack SPARQL suite (20 queries)"; \
	  "$(PYTHON)" packages/nde-v10/test_nde.py > /dev/null || exit 1; \
	  echo "PASS check-python: nde SPARQL suite (5 queries + sampleSize)"; \
	  "$(PYTHON)" packages/genome-cognition/validate.py > /dev/null || exit 1; \
	  echo "PASS check-python: genome-cognition validate.py"; \
	fi

# CBQN: the hermetic graph witness runs.
check-bqn:
	@if [ -z "$(BQN)" ]; then echo "SKIP check-bqn: no bqn on PATH"; else \
	  "$(BQN)" packages/hermetic-graph/bqn/HermeticGraph.bqn > /dev/null || exit 1; \
	  echo "PASS check-bqn: HermeticGraph.bqn runs"; \
	fi

check-layout:
	python3 scripts/check_release.py --lane layout

check-agda:
	python3 scripts/check_release.py --lane agda

check-geometry-cbqn:
	sh packages/monarch-comparative-geometry/cbqn/check.sh

check-orch-or:
	sh packages/monarch-orch-or/check.sh

check-stack:
	python3 scripts/check_release.py --lane stack

RUBY ?= ruby
check-fibonacci-entanglement:
	"$(RUBY)" --disable-gems packages/monarch-fibonacci-entanglement/ruby/check.rb

check-array-scouts:
	RUBY="$(RUBY)" sh packages/monarch-fibonacci-entanglement/check-scouts.sh

check-release:
	python3 scripts/check_release.py

clean:
	@echo "Checks use temporary directories; no root build artifacts to clean."

bench-array-scouts:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  RUBY="$(RUBY)" SCOUT_BENCH_TMP="$$tmp" "$(RUBY)" --disable-gems packages/monarch-fibonacci-entanglement/ruby/benchmark.rb

check-uiua-scouts:
	RUBY="$(RUBY)" sh packages/monarch-fibonacci-entanglement/check-uiua.sh

.PHONY: check-toroidal-cognition
check-toroidal-cognition:
	sh packages/monarch-toroidal-cognition/check.sh

.PHONY: check-symbolic-geometry bench-symbolic-geometry
check-symbolic-geometry:
	sh packages/monarch-symbolic-geometry/check.sh

bench-symbolic-geometry:
	sh packages/monarch-symbolic-geometry/array-kernels/bench.sh

.PHONY: check-symbolic-rupture
check-symbolic-rupture:
	sh packages/monarch-symbolic-geometry/array-kernels/check-rupture.sh
	sh packages/monarch-symbolic-geometry/proofs/check.sh

GUILE ?= guile
.PHONY: check-symbolic-rupture-scheme
check-symbolic-rupture-scheme:
	cd packages/monarch-symbolic-geometry/rupture && "$(GUILE)" --no-auto-compile -s check-egyptian.scm
	cd packages/monarch-symbolic-geometry/rupture && "$(GUILE)" --no-auto-compile -s check-canonicalize.scm

.PHONY: analyze-symbolic-alphabet check-symbolic-alphabet
analyze-symbolic-alphabet:
	@cd packages/monarch-symbolic-geometry/rupture && "$(GUILE)" -s discover-alphabet.scm

check-symbolic-alphabet:
	@set -eu; tmp=$$(mktemp); trap 'rm -f "$$tmp"' 0; \
	  cd packages/monarch-symbolic-geometry/rupture; \
	  "$(GUILE)" -s discover-alphabet.scm > "$$tmp"; \
	  diff -u alphabet.expected.sexp "$$tmp"; cat "$$tmp"

.PHONY: check-eht-reconstruction bench-eht-reconstruction
check-eht-reconstruction:
	sh packages/monarch-eht-reconstruction/check.sh

bench-eht-reconstruction:
	sh packages/monarch-eht-reconstruction/bench.sh

.PHONY: check-symbolic-proofs
check-symbolic-proofs:
	sh packages/monarch-symbolic-geometry/proofs/check.sh

.PHONY: check-quantum-walk-symmetry bench-quantum-walk-symmetry
check-quantum-walk-symmetry:
	sh packages/monarch-quantum-walk-symmetry/check.sh

bench-quantum-walk-symmetry:
	sh packages/monarch-quantum-walk-symmetry/bench.sh

.PHONY: check-factorization bench-factorization
check-factorization:
	sh packages/monarch-factorization/check.sh

bench-factorization:
	sh packages/monarch-factorization/bench.sh

.PHONY: bench-replica-calculus
bench-replica-calculus:
	sh packages/monarch-factorization/bench-replica.sh

.PHONY: check-historical-confluence
check-historical-confluence:
	sh packages/monarch-historical-confluence/check.sh

.PHONY: check-holographic-reconstruction bench-holographic-reconstruction
check-holographic-reconstruction:
	sh packages/monarch-holographic-reconstruction/check.sh

bench-holographic-reconstruction:
	sh packages/monarch-holographic-reconstruction/bench.sh

.PHONY: check-binary-dyadic bench-binary-dyadic
check-binary-dyadic:
	sh packages/monarch-binary-dyadic/check.sh

bench-binary-dyadic:
	@sh packages/monarch-binary-dyadic/check.sh bench

.PHONY: check-hydride-identifiability check-isospectral-identifiability check-mechanism-identifiability
check-hydride-identifiability:
	sh packages/monarch-hydride-identifiability/check.sh

check-isospectral-identifiability:
	sh packages/monarch-isospectral-identifiability/check.sh

check-mechanism-identifiability: check-hydride-identifiability check-isospectral-identifiability

.PHONY: bench-mechanism-identifiability
bench-mechanism-identifiability:
	@sh scripts/bench_mechanism_identifiability.sh

.PHONY: check-fortran77 bench-fortran77 inspect-fortran77
check-fortran77:
	sh scripts/check_fortran77.sh

bench-fortran77:
	@sh scripts/check_fortran77.sh bench

inspect-fortran77:
	@sh scripts/check_fortran77.sh asm
