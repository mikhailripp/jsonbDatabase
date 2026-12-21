\set q '(Gaza|Italien)'

SELECT
  (data->>'id')::uuid AS id,
  data->'headline'->>'main' AS headline,
  regexp_count(data->>'text', :'q', 1, 'i') AS occurrences
FROM articles
WHERE data->>'text' != ''
  AND regexp_count(data->>'text', :'q', 1, 'i') > 0;


\set q '(USA|computer)'

SELECT
  data->>'id' AS id,
  data->'fields'->>'headline' AS headline,
  regexp_count(data->'fields'->>'bodyText', :'q', 1, 'i') AS occurrences
FROM guardian_articles
WHERE data->'fields'->>'bodyText' != ''
  AND regexp_count(data->'fields'->>'bodyText', :'q', 1, 'i') > 0
