from pathlib import Path
import json
from rdflib import Graph, Namespace, RDF
from rdflib.compare import isomorphic
p = Path(__file__).resolve().parent
m = Namespace('https://example.org/monarch/dird#')
g = Graph().parse(p/'monarch.owl', format='xml')
t = Graph().parse(p/'monarch.ttl', format='turtle')
assert isomorphic(g,t)
rows = json.loads((p/'manifest.json').read_text())
reports = set(g.subjects(RDF.type,m.Report))
assert len(reports)==len(rows)==37
assert {int(g.value(r,m.catalogNumber)) for r in reports}==set(range(1,38))
assert sum(int(g.value(r,m.inventoryPages)) for r in reports)==1473
for r in reports:
    for prop in (m.catalogNumber,m.inventoryPages,m.hasTopic,m.catalogSource,m.acquisition):
        assert len(list(g.objects(r,prop)))==1
    assert g.value(r,m.catalogSource)==m.FOIA001592018
    assert g.value(r,m.acquisition) in (m.NotAcquired,m.CatalogOnly)
for row in rows:
    r=m[row['id']]
    assert r in reports and int(g.value(r,m.inventoryPages))==row['inventory_pages']
    assert g.value(r,m.acquisition)==m[row['acquisition']] and row['pdf_sha256'] is None
cs=set(g.subjects(RDF.type,m.CandidateInvariant))
assert len(cs)==5
for c in cs:
    assert g.value(c,m.evidenceStatus)==m.AnalystCandidate
    assert set(g.objects(c,m.motivatedBy)) <= reports
    assert list(g.objects(c,m.motivatedBy))
print(f'PASS: {len(reports)} catalog records; 1473 inventory pages; {len(g)} RDF triples; {len(cs)} candidate records; RDF serializations isomorphic; no PDF claims.')
