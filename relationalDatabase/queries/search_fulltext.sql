\set search_query 'Italien'

SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND (
      articles_rel.headline ILIKE '%' || replace(replace(replace(:'search_query', '\', '\\'), '%', '\%'), '_', '\_') || '%'
      OR articles_rel.alt_headline ILIKE '%' || replace(replace(replace(:'search_query', '\', '\\'), '%', '\%'), '_', '\_') || '%'
      OR articles_rel.content ILIKE '%' || replace(replace(replace(:'search_query', '\', '\\'), '%', '\%'), '_', '\_') || '%'
  );

\set search_query 'Italy'

SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND (
      articles_rel.headline ILIKE '%' || replace(replace(replace(:'search_query', '\', '\\'), '%', '\%'), '_', '\_') || '%'
      OR articles_rel.content ILIKE '%' || replace(replace(replace(:'search_query', '\', '\\'), '%', '\%'), '_', '\_') || '%'
  );