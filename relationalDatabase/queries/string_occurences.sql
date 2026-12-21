\set search_pattern '(Gaza|Italien)'

SELECT
    articles_rel.external_id AS id,
    articles_rel.headline,
    regexp_count(articles_rel.content, :'search_pattern', 1, 'i') AS occurrences
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND regexp_count(articles_rel.content, :'search_pattern', 1, 'i') > 0;

\set search_pattern '(USA|computer)'

SELECT
    articles_rel.external_id AS id,
    articles_rel.headline,
    regexp_count(articles_rel.content, :'search_pattern', 1, 'i') AS occurrences
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND regexp_count(articles_rel.content, :'search_pattern', 1, 'i') > 0;