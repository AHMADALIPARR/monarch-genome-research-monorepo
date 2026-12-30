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
Agda and CBQN were unavailable at authoring; native and full release
gates have not been run. The existing stack validator already demands
kernelPath/kernelBlob RDF records absent from the baseline stack
ontology; this change adds the new module's records only, without
altering existing evidence or weakening the gate.
