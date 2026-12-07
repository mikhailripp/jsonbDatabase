# pgbench-Aufgabe

## Vorbereitung
zunächst müssen die folgenden zwei Dateien kopiert werden:

```sh
docker compose cp benchmark/run_baseline.sh db:/tmp/run_baseline.sh
docker compose cp benchmark/pgbench.sql db:/tmp/pgbench.sql
```

## Ausfuehren

Mit den folgenden Commands koennen die Benchmarks fuer die queries durchlaufen werden:
1. starte Benchmark vor der Optimierung
2. führe Optimierung aus
3. starte Benchmark nach der Optimierung

```sh
docker compose exec -T db sh /tmp/run_baseline.sh /tmp/pgbench.sql /tmp/lauf-vorher
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d documentdb < benchmark/optimize.sql
docker compose exec -T db sh /tmp/run_baseline.sh /tmp/pgbench.sql /tmp/lauf-nachher
```

## Benchmark-Ergebnisse
Mit pgbench wurden 52 Abfragen vor und nach der Optimierung je dreimal gemessen. Zwei B-Tree-Indizes auf JSONB-Feldern beschleunigten 5 von 6 getesteten Filtern. Beim Spiegel-Filter Fernweh sank die mediane Laufzeit von 279,55 ms auf 2,56 ms (−99,1 %). Beim häufigeren Filter default blieb PostgreSQL beim sequenziellen Scan. Siehe dazu comparison/summary.csv

## Sonstiges

- `optimize.sql`: Anlegen der Indizes fuer `subchannel` (Spiegel) und `sectionId` (Guardian).
- `comparison/`: Messwerte jeweils vor- und nach dem Anlegen der Indizes


