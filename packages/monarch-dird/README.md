# Monarch DIRD — OWL and Agda research seed

## Scope and status
This is a catalog-level graph, not a full-text paper corpus. The DIA FOIA response of 2022-03-25 (FOIA-00159-2018) inventories 37 released reports and 1,473 pages. The September 18, 2026 disclosure republished the research collection. The source host could not be resolved from the execution environment; zero PDFs were acquired, no page text or equations were extracted, and no original document hashes were computed. Catalog labels are abbreviated analyst labels, not verbatim titles. Certain sensitive technical records are represented by catalog metadata only; no operational details are included.

Sources: https://www.secretmilitarytechnology.com/archive/FOIA_00159-2018 (transcribed inventory); https://www.cbsnews.com/news/ufo-files-uap-pentagon-6th-release/ (September release reporting). The page count is the FOIA inventory count, not a count of downloaded PDF pages.

## Files
- `monarch.owl`: RDF/XML ontology, importable into an OWL editor such as Protégé.
- `monarch.ttl`: same graph in Turtle.
- `manifest.json`, `catalog.csv`: catalog IDs (2022 FOIA inventory order, not 2026 DOW IDs), topics, counts and acquisition status.
- `candidate-invariants.json`: candidate statements and mappings to Agda symbols and motivating catalog records. Links do not assert that the law is present in a report.
- `agda/Inventory.agda`: concrete catalog count and page-count equality proof terms.
- `agda/Invariants.agda`: arithmetic, dimensional and evidence-workflow proof terms using only Agda builtins.
- `validate.py`: closed-world graph and manifest checks; `queries.rq`: sample SPARQL query.
- `SHA256SUMS`: checksums of package contents, not of source papers.

## Run
From this directory, with Python 3 and rdflib installed: `python3 validate.py`.
With Agda 2.9.0 (builtins only):
```sh
agda --safe --without-K --no-libraries --ignore-interfaces -i agda agda/Inventory.agda
agda --safe --without-K --no-libraries --ignore-interfaces -i agda agda/Invariants.agda
```
Both commands passed. The graph checks also passed with RDFLib 7.6.0. No OWL DL reasoner was run; OWL open-world semantics do not establish completeness or uniqueness by themselves.

## Scientific meaning
The candidate laws are independent mathematical constructions, not findings extracted from the original reports. C01/C02 prove commutativity and associativity of natural-number addition, not a normalization procedure or a result about quantum states. C03 checks dimensional equivalence, not an energy conversion or physical equality. C04 requires structurally typed observation and review records; it does not authenticate real observations or reviewers. C05 validates the catalog counts. A formal proof of a mathematical model never establishes physical realizability.

## Next research stage
Acquire the non-sensitive original papers, record hashes and page anchors, independently transcribe equations, formalize units and domains, distinguish assumptions from conclusions, and admit claims only after type checking and independent empirical review where applicable. Do not substitute OCR text for verified equations. Keep catalog facts, candidate laws, source-backed propositions, and empirical observations distinct.
