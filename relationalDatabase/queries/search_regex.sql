\set search_pattern '(Gaza|Italien)'

SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND (
      articles_rel.headline ~* :'search_pattern'
      OR articles_rel.alt_headline ~* :'search_pattern'
      OR articles_rel.content ~* :'search_pattern'
  );

\set search_pattern '(Gaza|Italy)'

SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND (
      articles_rel.headline ~* :'search_pattern'
      OR articles_rel.content ~* :'search_pattern'
  );