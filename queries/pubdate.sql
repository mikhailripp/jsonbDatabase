\set granularity 'week'

SELECT
	date_trunc(
		:'granularity', (data->>'date_published')::timestamptz
	) date_published,
	array_agg(data->>'id') articles
FROM articles
GROUP BY date_trunc(:'granularity', (data->>'date_published')::timestamptz)
;


SELECT
	date_trunc(
		:'granularity', (data->>'webPublicationDate')::timestamptz
	) date_published,
	array_agg(data->>'id') articles
FROM guardian_articles
GROUP BY date_trunc(:'granularity', (data->>'webPublicationDate')::timestamptz)
;
