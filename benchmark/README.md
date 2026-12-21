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
Mit pgbench wurden 52 Abfrage- und Parameterfaelle vor und nach der Optimierung je dreimal gemessen. Zwei B-Tree-Indizes auf JSONB-Feldern beschleunigten 5 von 6 getesteten Filtern. Beim Spiegel-Filter Fernweh sank die mediane Laufzeit von 279,55 ms auf 2,56 ms (−99,1 %). Beim häufigeren Filter default blieb PostgreSQL beim sequenziellen Scan. Siehe dazu comparison/summary.csv

## Sonstiges

- `optimize.sql`: Anlegen der Indizes fuer `subchannel` (Spiegel) und `sectionId` (Guardian).
- `comparison/`: Messwerte jeweils vor- und nach dem Anlegen der Indizes

## Aufgabe 2: Relationale Benchmarks

### Vorbereitung

Aus dem Repo-Root ausführen. Voraussetzung: `documentdb` enthält beide JSONB-Tabellen aus Aufgabe 1. Die Migration liest aus den JSONB-Tabellen.

```sh
export COMPOSE_FILE=/absoluter/pfad/zur/kurs/docker-compose.yaml
DB=relational_bench_1
docker compose exec -T db createdb -U postgres -T documentdb "$DB"
docker compose cp relationalDatabase db:/tmp/
docker compose cp benchmark/relational db:/tmp/
docker compose cp benchmark/run_baseline.sh db:/tmp/run_baseline.sh
docker compose exec -T -e PGTZ=UTC db psql -X -v ON_ERROR_STOP=1 -U postgres -d "$DB" -f /tmp/relationalDatabase/create.psql
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d "$DB" -c 'DROP INDEX IF EXISTS public.pgbench_spiegel_subchannel_idx, public.pgbench_guardian_section_idx;'
```


### Ausführen

1. JSONB-Vergleich und relationalen Benchmark ohne Zusatzindizes ausführen.
2. Relationale Indizes anlegen und erneut messen.
3. Ergebnisse aus dem Container holen.

```sh
docker compose exec -T -e PGDATABASE="$DB" -e PGTZ=UTC db sh /tmp/run_baseline.sh /tmp/relational/jsonb_compare.sql "/tmp/$DB/jsonb"
docker compose exec -T -e PGDATABASE="$DB" -e PGTZ=UTC db sh /tmp/run_baseline.sh /tmp/relational/pgbench.sql "/tmp/$DB/before"
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d "$DB" -f /tmp/relational/optimize.sql
docker compose exec -T -e PGDATABASE="$DB" -e PGTZ=UTC db sh /tmp/run_baseline.sh /tmp/relational/pgbench.sql "/tmp/$DB/after"
docker compose cp "db:/tmp/$DB" "./$DB"
```

Anschließend stehen die Messwerte in `jsonb/metrics.csv`, `before/metrics.csv` und `after/metrics.csv` im Ergebnisordner.

### Benchmark-Ergebnisse

Wir vergleichen JSONB-Abfragen mit relationalen Abfragen. Die drei neuen relationalen Abfragen haben keine zugehörige JSONB-Abfrage, deshalb ist hier kein Vergleich möglich. Die Mediane stehen in [`relational/results/summary.csv`](relational/results/summary.csv).


