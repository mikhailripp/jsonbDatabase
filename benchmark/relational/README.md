# Aufgabe 2: Relationaler Benchmark

Voraussetzung: laufender Kurs-Compose-Dienst `db`, PostgreSQL 16, beide JSONB-Tabellen aus Aufgabe 1 in `documentdb`. Aus dem Repo-Root ausfuehren. Die Befehle arbeiten auf einer neuen Kopie (`documentdb` darf beim Klonen keine aktiven Verbindungen haben); Datenbankname und Ergebnisordner muessen fuer einen neuen Lauf frei sein.

```sh
export COMPOSE_FILE=/absoluter/pfad/zur/kurs/docker-compose.yaml
docker compose exec -T db createdb -U postgres -T documentdb relational_bench
docker compose cp relationalDatabase db:/tmp/relational-schema
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d relational_bench -f /tmp/relational-schema/create.psql
docker compose cp benchmark/run_baseline.sh db:/tmp/relational-run.sh
docker compose cp benchmark/relational db:/tmp/relational-suite
run() {
  docker compose exec -T -e PGDATABASE=relational_bench -e PGTZ=UTC -e 'PGOPTIONS=-c statement_timeout=120000' db \
    sh /tmp/relational-run.sh "/tmp/relational-suite/$1" "/tmp/relational-results/$2"
}
run jsonb_compare.sql jsonb
run pgbench.sql before
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d relational_bench -f /tmp/relational-suite/filter_plans.sql
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d relational_bench -f /tmp/relational-suite/optimize.sql
run pgbench.sql after
docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d relational_bench -f /tmp/relational-suite/filter_plans.sql
docker compose cp db:/tmp/relational-results ./relational-results
```

Falls die Quelldatenbank schon die zwei optionalen JSONB-Benchmarkindizes aus Aufgabe 1 enthaelt, diese **nur in der Kopie** vor dem ersten Lauf entfernen (`pgbench_spiegel_subchannel_idx`, `pgbench_guardian_section_idx`). Die mitgelieferten Messungen verwenden keine dieser Zusatzindizes. Jede Variante: ein Warm-up, drei Messungen mit je einer Transaktion und einem Client; verglichen wird die mediane Latenz, kein belastbarer Durchsatz. Kein Python fuer Ausfuehrung und Migration noetig. `build.py` und `report.py` sind optionale Entwicklungswerkzeuge. `report.py` erwartet die drei `metrics.csv` als `jsonb.csv`, `before.csv` und `after.csv` in einem gemeinsamen Ordner.

`pgbench.sql` enthaelt alle 38 relationalen Gegenstuecke zu Aufgabe 1 und drei neue Fragestellungen. `jsonb_compare.sql` wiederholt Aufgabe 1 mit abgeglichenen Ausgaben und Regeln: Filter liefern Artikel-IDs; Autoren entsprechen Contributor-Tags; Themen sind dedupliziert (Guardian: Keyword-Tags); kombinierte Wort-/Satzzaehlung berechnet die Wortzahl aus dem Text. Die Listenausgabe verwendet auf beiden Seiten sortierte Themen pro Artikel. Die Originalvorlagen und historischen Zeiten unter `benchmark/` bleiben separat. Die drei relationalen Zusatzfaelle haben keinen JSONB-Zeitwert.

Messwerte: `results/summary.csv`. Filterplaene: `results/plans_before.txt` und `results/plans_after.txt`.

Die drei neuen Fragestellungen nutzen `article_authors` und `article_topics`: Themenrankings verbinden Autoren und Themen je Artikel; ein Anti-Join findet Autoren ohne Koautoren; ein rekursiver Join verfolgt Koautorenschaften bis zu drei Schritte. Im JSONB-Modell muessten Autor- und Themenlisten dafuer zuerst artikeluebergreifend aufgeloest und zugeordnet werden.
