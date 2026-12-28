# SPDX-License-Identifier: LicenseRef-Sovereign-Leviathan-SL-AGPL3-001
"""Validate the pinned source ledger, RDF/OWL parity and actual CBQN execution."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
from rdflib import Graph, Namespace, RDF, URIRef
from rdflib.compare import isomorphic

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
MG = Namespace("https://example.org/monarch-stack-integration#")
MIND = ROOT / "packages/monarch-quantum-mind"

def git_blob(data):
    return hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()

def require(condition, message):
    if not condition:
        raise RuntimeError(message)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--catalog-only", action="store_true")
    args = parser.parse_args()
    manifest = json.loads((HERE / "manifest.json").read_text())
    modules = manifest["modules"]
    actual = {str(p.relative_to(ROOT)) for p in (ROOT / "packages").rglob("*.agda")}
    require(actual == {m["path"] for m in modules}, "Agda inventory mismatch")
    require(len({m["id"] for m in modules}) == len(modules), "duplicate module IDs")
    for m in modules:
        data = (ROOT / m["path"]).read_bytes()
        digest = git_blob(data)
        require(digest == m["blob"], "source changed: " + m["path"])
        require(b"--safe --without-K" in data and b"LicenseRef-Sovereign-Leviathan-SL-AGPL3-001" in data, "missing safety/header: " + m["path"])
        if m["theorem"]:
            require((m["theorem"] + " :").encode() in data, "missing theorem anchor: " + m["id"])
        kernel = (ROOT / m["kernel"]).resolve()
        require(kernel.is_relative_to(ROOT) and kernel.suffix == ".bqn" and kernel.is_file(), "invalid kernel: " + m["id"])
        require(git_blob(kernel.read_bytes()) == m["kernelBlob"], "kernel changed: " + m["id"])
        for dep in m.get("kernelDependencies", []):
            imported = (ROOT / dep["path"]).resolve()
            require(imported.is_relative_to(ROOT) and imported.is_file(), "missing kernel dependency")
            require(git_blob(imported.read_bytes()) == dep["blob"], "kernel dependency changed: " + dep["path"])
    graph = Graph().parse(HERE / "ontology/monarch-stack.ttl", format="turtle")
    xml = Graph().parse(HERE / "ontology/monarch-stack.owl", format="xml")
    require(isomorphic(graph, xml), "OWL serialization mismatch")
    mind = Graph().parse(MIND / "ontology/quantum-mind.ttl", format="turtle")
    mind_xml = Graph().parse(MIND / "ontology/quantum-mind.owl", format="xml")
    require(isomorphic(mind, mind_xml), "quantum-mind OWL serialization mismatch")
    graph += mind
    # Load existing source ontologies without changing their evidence semantics.
    for path in ("packages/genome-stack/genome_stack.ttl", "packages/genome-cognition/ontology/genome_cognition_v9.ttl"):
        graph.parse(ROOT / path, format="turtle")
    def query(name):
        return list(graph.query((HERE / "sparql" / name).read_text()))
    coverage = query("01_proof_coverage.rq")
    require({(str(row.path), str(row.blob)) for row in coverage} == {(m["path"], m["blob"]) for m in modules} and len(coverage) == len(modules), "RDF source inventory mismatch")
    for m in modules:
        witness = MG[m["id"] + "-finite"]
        require({str(v) for v in graph.objects(witness, MG.kernelPath)} == {m["kernel"]}, "RDF kernel path mismatch")
        require({str(v) for v in graph.objects(witness, MG.kernelBlob)} == {m["kernelBlob"]}, "RDF kernel blob mismatch")
    actual_edges = {(int(row.shell), int(row.i), int(row.j)) for row in query("02_lattice_edges.rq")}
    expected_edges = set()
    for lattice in manifest["lattices"]:
        s, points = lattice["s"], lattice["points"]
        require(len(points) == 1 + 3*s*(s+1), "shell count mismatch")
        require(len(set(map(tuple, points))) == len(points), "duplicate site")
        require(all(max(abs(q), abs(r), abs(q+r)) <= s for q,r in points), "invalid axial site")
        recomputed = {(i,j) for i,(q,r) in enumerate(points) for j,(u,v) in enumerate(points) if i<j and max(abs(q-u), abs(r-v), abs(q-u+r-v)) == 1}
        require(recomputed == set(map(tuple,lattice["edges"])), "edge mismatch")
        require(len(recomputed) == 3*s*(3*s+1), "shell edge count mismatch")
        for i,(q,r) in enumerate(points):
            site = MG[f"s{s}-site{i}"]
            require((MG[f"shell{s}"], MG.hasSite, site) in graph and int(graph.value(site,MG.q)) == q and int(graph.value(site,MG.r)) == r, "RDF geometry mismatch")
        expected_edges.update((s,i,j) for i,j in recomputed)
    require(actual_edges == expected_edges, "SPARQL edge mismatch")
    mappings = query("03_genome_model_boundaries.rq")
    require(len(mappings) == 5 + 2*len(manifest["quantum_mind"]) and all(str(row.status) == "unverified_hypothesis" for row in mappings), "hypothesis boundary violated")
    require(not query("04_missing_witness.rq"), "missing finite witness")
    for model, names in manifest["model_module_links"].items():
        require(set(graph.objects(MG[model], MG.hasFormalModule)) == {MG[name] for name in names}, "model-module link mismatch")
    joined = query("05_genome_formal_join.rq")
    require({row.module for row in joined} == {MG[name] for name in manifest["model_module_links"]["TubulinAssemblyModel"]}, "genome/formal module join mismatch")
    require(all(str(row.status) == "unverified_hypothesis" for row in joined), "genome/formal join evidence boundary violated")
    def mind_query(name):
        return list(graph.query((MIND / "sparql" / name).read_text()))
    model_ids = {MG[m["id"]] for m in manifest["quantum_mind"]}
    for name in ("substrate_comparison.rq", "genome_substrate_mapping.rq", "geometry_dependencies.rq"):
        rows = mind_query(name)
        require(len(rows) == len(model_ids) and {row.model for row in rows} == model_ids, "missing substrate: " + name)
        require(all(str(row.status) == "unverified_hypothesis" for row in rows), "substrate evidence boundary violated")
    rows = mind_query("coherence_observables.rq")
    expected = {(MG[m["id"]], MG[n]) for m in manifest["quantum_mind"] for n in m["modules"]}
    require({(row.model,row.module) for row in rows} == expected and len(rows) == len(expected), "substrate witness join mismatch")
    require(all(str(row.status) == "unverified_hypothesis" for row in rows), "substrate witness evidence boundary violated")
    require(not mind_query("unsupported_claims.rq"), "unsupported claim admitted")
    print(f"PASS catalog: {len(modules)} pinned modules; {len(expected_edges)} edges; OWL parity; {len(mappings)} explicit hypotheses", flush=True)
    if args.catalog_only:
        return
    binary = os.getenv("CBQN") or shutil.which("cbqn") or shutil.which("bqn") or shutil.which("BQN")
    require(binary is not None and shutil.which(binary) is not None, "CBQN executable not found; set CBQN=/path/to/bqn")
    groups = {}
    for m in modules:
        groups.setdefault(m["kernel"], []).append(m)
    for kernel, members in groups.items():
        expected = [m.get("passLine", "PASS " + m["id"]) for m in members]
        path = ROOT / kernel
        run = subprocess.run([binary, path.name], cwd=path.parent, check=True, capture_output=True, text=True)
        lines = run.stdout.splitlines()
        if all(m.get("diagnosticOutput", False) for m in members):
            lines = [line for line in lines if line.startswith("PASS ")]
        require(lines == expected, "missing, duplicate, or unexpected CBQN witness output: " + kernel + "\n" + run.stdout + run.stderr)
        print(run.stdout, end="")
    print("PASS finite CBQN witnesses; not a substitute for Agda typechecking")

if __name__ == "__main__":
    main()
