#!/usr/bin/env python3
"""Summarize completed runs and reject missing cases or repetitions."""
import argparse
import csv
from pathlib import Path
import re
from statistics import median

HERE = Path(__file__).resolve().parent


def expected(bundle):
    body = bundle.read_text(encoding='utf-8')
    cases = re.findall(r'^-- case \d+: (\w+)\n(.*?)(?=^-- case |^\\else)', body, re.M | re.S)
    assert cases and len({name for name, _ in cases}) == len(cases)
    keys = set()
    for name, sql in cases:
        arrays = re.findall(r"\(ARRAY\[([^\]]+)\]\)\[1 \+ :variant\]", sql)
        sizes = {len(array.split("', '")) for array in arrays}
        assert len(sizes) <= 1, name
        keys.update((name, str(v)) for v in range(next(iter(sizes), 1)))
    return keys


def load(path, keys):
    cases = {}
    with path.open(newline='') as f:
        for row in csv.DictReader(f):
            key = row['query'], row['variant']
            runs = cases.setdefault(key, {})
            assert row['transactions'] == '1' and row['failed'] == '0'
            assert row['run'] not in runs
            runs[row['run']] = float(row['avg_latency_ms'])
    assert cases.keys() == keys, path
    assert all(r.keys() == {'1', '2', '3'} for r in cases.values()), path
    return {key: (median(r.values()), min(r.values()), max(r.values())) for key, r in cases.items()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('results', nargs='?', type=Path, default=HERE / 'results')
    folder = parser.parse_args().results
    paired = expected(HERE / 'jsonb_compare.sql')
    relational = expected(HERE / 'pgbench.sql')
    assert paired < relational
    j = load(folder / 'jsonb.csv', paired)
    b = load(folder / 'before.csv', relational)
    a = load(folder / 'after.csv', relational)
    with (folder / 'summary.csv').open('w', newline='') as f:
        writer = csv.writer(f, lineterminator='\n')
        writer.writerow(['query', 'variant', 'jsonb_ms', 'relational_before_ms', 'relational_after_ms',
                         'relational_before_vs_jsonb_pct', 'relational_after_vs_before_pct', 'index_assessment'])
        for key in b:
            before, after = b[key][0], a[key][0]
            base = j[key][0] if key in j else None
            change = (after / before - 1) * 100
            assessment = 'not targeted'
            if key[0].startswith('simple_filtering'):
                assessment = ('faster' if change <= -10 and a[key][2] < b[key][1] else
                              'slower' if change >= 10 and a[key][1] > b[key][2] else 'inconclusive')
            writer.writerow([*key, f'{base:.3f}' if base is not None else '', f'{before:.3f}', f'{after:.3f}',
                             f'{(before / base - 1) * 100:+.1f}' if base else '', f'{change:+.1f}', assessment])
    print(f'{len(paired)} paired cases, {len(relational)} relational cases, '
          f'{3 * (len(paired) + 2 * len(relational))} verified measurements')


if __name__ == '__main__':
    main()
