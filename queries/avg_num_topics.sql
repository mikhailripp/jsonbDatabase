SELECT (data->'breadcrumbs'->>1) AS section,
  count(*) AS count_articles,
  avg(jsonb_array_length(data->'topics')) AS avarage_topics_num
FROM articles
GROUP BY section
ORDER BY avarage_topics_num DESC;

SELECT
  data->>'sectionName' AS section,
  count(*) AS count_articles,
  avg(jsonb_array_length(data->'tags')) AS avarage_topics_num
FROM guardian_articles
GROUP BY section
ORDER BY avarage_topics_num DESC;