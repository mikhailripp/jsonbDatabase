SELECT extract(hour FROM (data->>'date_published')::timestamptz)::int AS pub_hour, count(*) AS count_articles
FROM articles
GROUP BY pub_hour
ORDER BY pub_hour;

SELECT extract(hour FROM (data->>'webPublicationDate')::timestamptz)::int AS pub_hour,
  count(*) AS count_articles
FROM guardian_articles
GROUP BY pub_hour
ORDER BY pub_hour;