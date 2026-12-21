SELECT extract(hour FROM articles_rel.published_at)::int AS pub_hour,
       count(*) AS count_articles
FROM articles_rel
JOIN publishers USING (publisher_id)
WHERE publishers.name = 'spiegel'
GROUP BY pub_hour
ORDER BY pub_hour;

SELECT extract(hour FROM articles_rel.published_at)::int AS pub_hour,
       count(*) AS count_articles
FROM articles_rel
JOIN publishers USING (publisher_id)
WHERE publishers.name = 'guardian'
GROUP BY pub_hour
ORDER BY pub_hour;
