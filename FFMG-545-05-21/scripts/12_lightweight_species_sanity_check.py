#!/usr/bin/env python3
"""Lightweight k-mer/MinHash species sanity check for assembled genomes.

This script is intended as a small, transparent supplementary check when large
species-classification databases are unavailable. It compares a query assembly
against a small panel of reference genomes using canonical DNA k-mers and a
fixed-size MinHash sketch.
"""

from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import math
from pathlib import Path


def open_text(path: Path):
    if path.suffix == ".gz":
        return gzip.open(path, "rt")
    return path.open("rt")


def fasta_sequence(path: Path) -> str:
    chunks: list[str] = []
    with open_text(path) as handle:
        for line in handle:
            if line.startswith(">"):
                continue
            chunks.append(line.strip().upper())
    return "".join(chunks)


def revcomp(seq: str) -> str:
    table = str.maketrans("ACGT", "TGCA")
    return seq.translate(table)[::-1]


def hash_kmer(kmer: str) -> int:
    digest = hashlib.blake2b(kmer.encode("ascii"), digest_size=8).digest()
    return int.from_bytes(digest, "big")


def minhash_sketch(seq: str, k: int, sketch_size: int) -> set[int]:
    hashes: set[int] = set()
    valid = set("ACGT")
    for i in range(0, len(seq) - k + 1):
        kmer = seq[i : i + k]
        if set(kmer) <= valid:
            canonical = min(kmer, revcomp(kmer))
            hashes.add(hash_kmer(canonical))
    if len(hashes) <= sketch_size:
        return hashes
    return set(sorted(hashes)[:sketch_size])


def mash_like_distance(jaccard: float, k: int) -> float | str:
    if jaccard <= 0:
        return "NA"
    value = (2 * jaccard) / (1 + jaccard)
    if value <= 0:
        return "NA"
    return -(1 / k) * math.log(value)


def parse_ref(ref_arg: str) -> tuple[str, Path]:
    label, sep, path = ref_arg.partition("=")
    if not sep:
        raise ValueError(f"Reference must be LABEL=PATH, got: {ref_arg}")
    return label, Path(path)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--query", required=True, type=Path)
    parser.add_argument("--reference", action="append", required=True)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--k", type=int, default=21)
    parser.add_argument("--sketch-size", type=int, default=100000)
    args = parser.parse_args()

    query_seq = fasta_sequence(args.query)
    query_sketch = minhash_sketch(query_seq, args.k, args.sketch_size)

    rows = []
    for ref in args.reference:
        label, path = parse_ref(ref)
        ref_seq = fasta_sequence(path)
        ref_sketch = minhash_sketch(ref_seq, args.k, args.sketch_size)
        shared = len(query_sketch & ref_sketch)
        union = len(query_sketch | ref_sketch)
        jaccard = shared / union if union else 0.0
        distance = mash_like_distance(jaccard, args.k)
        rows.append(
            {
                "reference": label,
                "path": str(path),
                "query_bases": len(query_seq),
                "reference_bases": len(ref_seq),
                "k": args.k,
                "sketch_size": args.sketch_size,
                "query_sketch_hashes": len(query_sketch),
                "reference_sketch_hashes": len(ref_sketch),
                "shared_hashes": shared,
                "jaccard": f"{jaccard:.8f}",
                "mash_like_distance": distance if isinstance(distance, str) else f"{distance:.8f}",
            }
        )

    rows.sort(key=lambda row: float(row["jaccard"]), reverse=True)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("w", newline="") as handle:
        writer = csv.DictWriter(
            handle, fieldnames=list(rows[0].keys()), delimiter="\t", lineterminator="\n"
        )
        writer.writeheader()
        writer.writerows(rows)


if __name__ == "__main__":
    main()
