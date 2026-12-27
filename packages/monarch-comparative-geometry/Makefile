AGDA ?= agda
JAVA ?= java
CC ?= cc
ALLOY_JAR ?=

.PHONY: check agda alloy native

check: agda alloy native

agda:
	$(AGDA) --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/MatrixProperties.agda
	$(AGDA) --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i agda agda/SignedEncoding.agda

alloy:
	@test -n "$(ALLOY_JAR)" && test -f "$(ALLOY_JAR)" || { echo "Set ALLOY_JAR to the Alloy 6.2.0 distribution jar" >&2; exit 1; }
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  mkdir -p "$$tmp/home"; \
	  $(JAVA) -Duser.home="$$tmp/home" -jar "$(ALLOY_JAR)" exec -n -c '*' -t text -o "$$tmp/out" alloy/Geometry.als; \
	  grep -Fq 'skolem $$NondegenerateUnconditional_b={0}' "$$tmp/out/NondegenerateUnconditional-solution-0.txt"; \
	  grep -Fq 'skolem $$DeterminantPreservedNonzero_b={2}' "$$tmp/out/DeterminantPreservedNonzero-solution-0.txt"; \
	  test -f "$$tmp/out/AtTwoWitness-solution-0.txt"; \
	  test ! -e "$$tmp/out/NondegenerateConditional-solution-0.txt"; \
	  test ! -e "$$tmp/out/SignaturePreserved-solution-0.txt"

native:
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	  $(CC) -std=c11 -O2 -Wall -Wextra -Werror native/check-encoding.c -o "$$tmp/check-encoding"; \
	  "$$tmp/check-encoding"
