# NDE and GCP entry points

Both packages are already in the repository. Run from the root:

```sh
python3 packages/nde-v10/test_nde.py
swipl -q -s packages/gcp-import-v11/gcp_observations.pl -g 'well_formed(0), halt' -t halt
```

- [NDE studies](../packages/nde-v10/README.md): ontology, source-attributed
  study summaries, Prolog, Lean and SPARQL. The test requires RDFLib.
- [GCP import](../packages/gcp-import-v11/README.md): 32 published
  15-minute aggregates, not raw one-second samples.

[Root check coverage](../STATUS.md)
