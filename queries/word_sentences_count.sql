SELECT
  (data->>'id')::uuid AS id,
  data->'headline'->>'main' AS headline,
  regexp_count(data->>'text', '\S+') AS word_count,
  regexp_count(data->>'text', '[.!?]+') AS sentence_count
FROM articles
WHERE data->>'text' <> '';

SELECT
  data->>'id' AS id,
  data->'fields'->>'headline' AS title,
  data->'fields'->>'wordcount' AS word_count,
  regexp_count(data->'fields'->>'bodyText', '[.!?]+') AS sentence_count
FROM guardian_articles
WHERE data->'fields'->>'bodyText' <> ''