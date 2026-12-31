# Historical rewriting and confluence

Generic completion of the supplied Historical.Meta.Confluence draft.
The four Historical.Normalize, Historical.SoundLaw, Historical.Feature
and Historical.Segment dependencies were not found in Monarch. The
kernel uses only Agda built-ins; no substitute phonology or corpus is
introduced.

- Forward reflexive-transitive closure, joinability and local confluence.
- Newman’s lemma: termination (well-foundedness of the reverse relation)
  plus local confluence implies confluence.
- Uniqueness of reachable normal forms.
- Terminating diamond and nonconfluent terminating fork controls.

The generic theorem does not establish actual historical sound-law
termination or critical-pair joinability. Those are obligations for a
future instantiation with the real rule system.

```sh
make check-historical-confluence
```

Agda 2.9.0, safe/without-K, no external libraries. The CBQN fixture
checks the two finite graphs, not the general theorem. Independently,
JavaScript enumeration of all 64 forward-edge graphs on four ordered
vertices found 43 locally confluent and 43 confluent, with no disagreement.
The initial draft had no native execution; the native verification below
records the checked extension. Kernel path and blob metadata are pinned
in the combined stack and quantum-mind ontologies.

## Indexed numeral grammar and stage-indexed sound rewrites

```text
Supplied numeral labels -> Grammar Word family radix stage -> indexed numeral AST
                                              |             -> exact arithmetic evaluator
                                              +------------ -> partial lexical rendering
Segment alphabet + stress evidence -> contextual local rewrite -> heterogeneous trace
                                           |                    -> rule provenance
                                           +------------------> packed confluence relation
```

| Module | Formal content |
| --- | --- |
| [Grammar](agda/Historical/Numeral/Grammar.agda) | Exact finite unit indices, lexical atoms, arithmetic constructors and evaluator correctness |
| [LexicalLabel](agda/Historical/Numeral/LexicalLabel.agda) | Supplied labels with explicit reconstruction/spelling/transliteration/gloss tags |
| [IE](agda/Historical/Numeral/IE.agda) | PIE, Latin, Proto-Germanic decimal and separate base-12 model, Old English gloss |
| [Sumerian](agda/Historical/Numeral/Sumerian.agda) | Partial base-60 label table with four supplied values |
| [Numeral tests](agda/Historical/Numeral/Tests.agda) | 45 closed test propositions, two additional arithmetic terms |
| [SoundLaw](agda/Historical/SoundLaw.agda) | Contextual replacement, heterogeneous closure, provenance, gloss and token-count preservation, packed relation bridge |
| [Sound-law tests](agda/Historical/SoundLawTests.agda) | All eleven rule IDs exercised; synthetic father chain, stage/stress rejection and identity-loop witness |

The original feature/segment representations are not vendored or fabricated.
The grammar is generic over its surface type; lexical labels are transcribed
from the supplied specification and unknown forms are explicit `nothing`.
The sound calculus is generic over an alphabet and stress predicate; its
concrete fixture uses distinct symbolic tokens, not phonological features.
Atomic 11 and 12 are supported in a decimal grammar without falsifying a
bound. Arithmetic validity is separate from historical morphological evidence.

The simplified father example uses the explicit local sequence

```text
P A₀ T E R -> F A₀ T E R -> F A₀ Θ E R -> F A₀ Ð E R
          GrimmP        GrimmT        VernerT
```

Here A₀ is an explicitly unstressed symbolic vowel. The original direct
t-to-ð step is rejected. The specified i_t_a gemination context is a
synthetic rule, not a complete historical law. Long consonants and
affricates are separate tokens in this fixture. An identity analogy edge
is a self-loop: `analogy-obstructs-termination` proves that termination of
the unrestricted packed sound-step relation is impossible. The generic
Newman theorem therefore cannot be applied to it without a different
termination-preserving relation and a local-confluence proof.

## Native verification

```sh
make check-historical-confluence AGDA=agda CBQN=BQN
```

Agda 2.9.0 and CBQN c7604dc (Linux x86-64): the eight modules type-check
with safe/without-K and bundled built-ins. The gate rejects nine incorrect
numeral and sound-law sources by type error. CBQN tests all 64 ordered
four-node acyclic graphs with full reachability (43 locally confluent,
43 globally confluent, no mismatches) and independent finite numeral and
sound-token fixtures. No new postulates, termination overrides or
unsolved holes. These are formal and synthetic checks, not historical
phonetic validation or a confluence theorem for the concrete sound system.
