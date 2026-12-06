SELECT author, count(DISTINCT data->'breadcrumbs'->>1) AS topics_count,
  count(*) AS articles_number
FROM articles, jsonb_array_elements_text(data->'author'->'names') AS author
GROUP BY author
ORDER BY topics_count DESC, articles_number DESC;

SELECT tag->>'webTitle' AS author, count(DISTINCT data->>'sectionName') AS topics_count,
  count(*) AS articles_number
FROM guardian_articles, jsonb_array_elements(data->'tags') AS tag
WHERE tag->>'type' = 'contributor'
GROUP BY author
ORDER BY topics_count DESC, articles_number DESC;