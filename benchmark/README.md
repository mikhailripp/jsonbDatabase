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

## Relationale Benchmark-Grundlage

Die Ausfuehrungsanleitung fuer Aufgabe 2 und der neu gemessene JSONB-Vergleich stehen in [`relational/README.md`](relational/README.md). Die Befehle und Messwerte oben gehoeren zu Aufgabe 1.

`relationalDatabase/create.psql` erzeugt das Schema und migriert aus den JSONB-Tabellen.
Stand der Verifikation: 37.052 Spiegel- und 25.000 Guardian-Artikel, 62 Spiegel-Subchannels und
161.538 Guardian-Artikel-Themen-Zuordnungen. Alle Abfragen unter `relationalDatabase/queries/` laufen.

**Direkt paarbar** (gleiche Information, gleiche Filterwerte; Array-Reihenfolge nicht garantiert):
`authors_with_most_versatility`, `popular_hours`, `pubdate`, `search_fulltext`, `search_regex`,
`sentence_count`, `simple_filtering`, `string_occurences`, `word_count` (jeweils Spiegel und Guardian)
sowie `text_length` fuer Spiegel. Spiegel filtert ueber `subchannel`; Guardian
`sectionId='technology'` entspricht `sections.name='Technology'`.

**Bewusste Abweichungen:**

- `array_extract`: relational werden normalisierte Listen (Spiegel: Themen, Guardian: Autoren) statt
  der rohen JSONB-Breadcrumbs- bzw. Tag-ID-Listen extrahiert.
- `avg_num_topics`: relational zaehlt je Artikel nur unterschiedliche Themen; JSONB zaehlt auch
  doppelte Listeneintraege. Guardian wertet relational nur Keyword-Themen aus, JSONB alle Tags
  einschliesslich Contributors.
- `group_topics`: relational dedupliziert Themenzuordnungen; bei Spiegel weicht die Zuordnungszahl
  dadurch leicht von JSONB ab (145.074 statt 145.142 Listeneintraege). Guardian gruppiert relational
  nach Keyword-Themen; die JSONB-Abfrage gruppiert dort nach `sectionId`.
- `word_sentences_count`: bei Guardian verwendet JSONB das gespeicherte `wordcount`, relational die
  aus dem Text berechnete Wortzahl. Spiegel ist direkt vergleichbar.
- `text_length`: relational zusaetzlich fuer Guardian; JSONB nur Spiegel.

**Nur relational:** Die drei Custom Queries `author_topic_rank`, `authors_no_rel` (Autoren ohne
gemeinsame Artikel) und `collaboration_distance` (bis drei Hops ab einem Autor) haben keine
gemessene JSONB-Entsprechung.


