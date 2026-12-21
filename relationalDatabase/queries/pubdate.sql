\set granularity 'week'

SELECT
    date_trunc(:'granularity', articles_rel.published_at) AS date_published,
    array_agg(articles_rel.external_id) AS articles
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
GROUP BY date_trunc(:'granularity', articles_rel.published_at);

SELECT
    date_trunc(:'granularity', articles_rel.published_at) AS date_published,
    array_agg(articles_rel.external_id) AS articles
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
GROUP BY date_trunc(:'granularity', articles_rel.published_at);
