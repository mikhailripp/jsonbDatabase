SELECT articles_rel.external_id AS id, char_length(COALESCE(articles_rel.content, '')) AS text_length
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel';

SELECT articles_rel.external_id AS id, char_length(COALESCE(articles_rel.content, '')) AS text_length
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian';