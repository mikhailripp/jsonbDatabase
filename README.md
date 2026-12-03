# Document Databases

PostgreSQL 16 in Docker with the Spiegel Online (`articles`) and The Guardian (`guardian_articles`) datasets.

## Requirements

- Docker and Docker Compose
- jq

## Setup

1. Clone the repository and enter the directory.

2. Put the Spiegel JSON files into `./articles/`. (`guardian.jsonl.gz` is already included.)

3. Start PostgreSQL:

```bash
docker compose up -d
```

4. Wait a few seconds for PostgreSQL to initialize, then create the database and import both datasets:

```bash
chmod +x createdb
./createdb
```

## Queries

Run a query file from `queries/`:

```bash
docker compose exec -T db psql -U postgres -d documentdb < queries/<file>.sql
```

## Stop / Reset

Stop container:

```bash
docker compose stop
```

Delete container and database data:

```bash
docker compose down -v
```