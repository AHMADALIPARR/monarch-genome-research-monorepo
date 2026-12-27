AGDA ?= agda
CC ?= cc
NM ?= nm

.PHONY: check proof native

check: proof native

proof:
	$(AGDA) --safe --without-K --no-libraries --ignore-interfaces --no-write-interfaces -i . -i .. InstructionCorrespondence.agda

native:
	@set -eu; \
	b=$$(mktemp -d); trap 'rm -rf "$$b"' EXIT; \
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror trace-elf.c single-step.S -o "$$b/trace-elf"; \
	$(CC) -std=c11 -O2 -Wall -Wextra -Werror ../test.c identity.S -o "$$b/identity"; \
	original=$$($(NM) --defined-only ../xor-check | awk '$$3 == "xor_roundtrip" {print $$1}'); \
	control=$$($(NM) --defined-only "$$b/identity" | awk '$$3 == "xor_roundtrip" {print $$1}'); \
	"$$b/trace-elf" ../xor-check "$$original"; \
	"$$b/trace-elf" "$$b/identity" "$$control" --identity
