SELECT
    articles_rel.external_id AS id,
    regexp_count(COALESCE(articles_rel.content, ''), '[A-ZÄÖÜ][^.!?]*[.!?]') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel';

SELECT
    articles_rel.external_id AS id,
    regexp_count(COALESCE(articles_rel.content, ''), '[A-Z][^.!?]*[.!?]') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian';