-- Relational adaptation: lists are reconstructed from normalized junctions.
-- Spiegel uses topics and Guardian author names, rather than the raw
-- breadcrumbs/tag-id lists of the JSONB source query.
SELECT articles_rel.external_id AS id, array_agg(topics.topic) AS topics
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
LEFT JOIN article_topics ON article_topics.article_id = articles_rel.article_id
LEFT JOIN topics ON topics.topic_id = article_topics.topic_id
WHERE publishers.name = 'spiegel'
GROUP BY articles_rel.article_id, articles_rel.external_id;

SELECT articles_rel.external_id AS id, array_agg(authors.name) AS authors
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
LEFT JOIN article_authors ON article_authors.article_id = articles_rel.article_id
LEFT JOIN authors ON authors.author_id = article_authors.author_id
WHERE publishers.name = 'guardian'
GROUP BY articles_rel.article_id, articles_rel.external_id;