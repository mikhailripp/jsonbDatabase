# Contributon Statement Group 4 Split B

## Abgabe 1 (7.12.26)
In unserer Gruppe haben wir die Aufgaben wie folgt aufgeteilt:
- Tobias hat die Spiegel-Artikel in die Datenbank importiert und an den Queries für Spiegel und
The Guardian gearbeitet.
- Sebastian hat ebenfalls an den Queries gearbeitet.
- Mikhail hat die Artikel von The Guardian importiert und die drei eigenen Queries für Spiegel und
The Guardian erstellt.
- Alec hat die pgbench-Templates erstellt, die Benchmarks ausgeführt und die Ergebnisse
gesammelt.
Insgesamt haben alle ihren Teil gut erledigt und gleichwertig zum Ergebnis beigetragen

## Abgabe 2 (21.12.26)
In unserer Gruppe haben wir die Aufgaben wie folgt aufgeteilt:
- Tobias:
  - relational schema
  - datenmigration von jsonb
  - custom queries
- Sebastian:
  - relational schema
- Mikhail:
  - Queries von jsonb zu relational übersetzt
- Alec:
  - datenmigration von jsonb
  - Queries von jsonb zu relational übersetzt
  - mehrere queries überarbeitet
  - pgbench-Templates erstellt
  - Benchmarks ausgeführt
  - Ergebnisse gesammelt. 
Insgesamt haben alle ihren Teil gut erledigt und gleichwertig zum Ergebnis beigetragen

## Aufgabe 2: Relationales Schema und Fragestellungen

Spiegel und Guardian nutzen ein gemeinsames Artikelschema. Eine Publisher-Referenz trennt die Quellen und bezieht jede Rubrik auf ihren Verlag. Interne Schluessel verbinden die Tabellen; externe Artikel-IDs bleiben als Text erhalten, weil Spiegel UUIDs und Guardian Pfad-IDs verwendet. `timestamptz` speichert Publikationszeitpunkte. Die Zuordnungstabellen fuer Autoren und Themen bilden n:m-Beziehungen ab und vermeiden wiederholte Eintraege pro Artikel.

Die drei neuen Abfragen nutzen diese Zuordnungen direkt: Themenrankings verbinden Autoren und Themen über Artikel; ein Anti-Join findet Autoren ohne Koautoren; ein rekursiver Join verfolgt Koautorenschaften über bis zu drei Schritte. In JSONB müssten die verschachtelten Listen dazu erst dokumentübergreifend aufgelöst und zugeordnet werden.

## Aufgabe 2: Benchmark-Ergebnisse

Unter PostgreSQL/pgbench 16.16 wurden 52 inhaltlich abgeglichene Fälle aus Aufgabe 1 und die drei neuen relationalen Abfragen gemessen, jeweils mit Warm-up und drei Messungen. Die JSONB-Vergleichswerte wurden unter denselben Bedingungen neu gemessen.

- **JSONB vs. relational:** Schon ohne zusätzliche Indizes sanken die medianen Latenzen der sechs ID-Filter um 93,9 bis 96,6 %. Bei der Guardian-Wortzählung war der Unterschied deutlich kleiner (10,98 s => 10,35 s).
- **Relational vor/nach Optimierung:** Zwei zusammengesetzte B-Tree-Indizes auf `(publisher_id, subchannel)` und `(publisher_id, section_id)` senkten die medianen Latenzen aller sechs Filter nochmals um 24,8 bis 89,0 %. Beispiel Spiegel/`Fernweh`: 281,55 ms (JSONB) => 15,08 ms (relational) => 1,66 ms (relational mit Index).

Vollständiger Vergleich je Abfrage: `benchmark/relational/results/summary.csv`. Die Ausführungspläne für einzelne Filter stehen im selben Ordner.
