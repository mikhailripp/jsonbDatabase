SELECT
    articles_rel.external_id AS id,
    articles_rel.headline,
    regexp_count(articles_rel.content, '\S+') AS word_count,
    regexp_count(articles_rel.content, '[.!?]+') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel';

SELECT
    articles_rel.external_id AS id,
    articles_rel.headline AS title,
    regexp_count(articles_rel.content, '\S+') AS word_count,
    regexp_count(articles_rel.content, '[.!?]+') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian';