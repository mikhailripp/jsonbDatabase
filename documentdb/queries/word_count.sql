SELECT (data->>'id')::uuid, regexp_count(data->>'text', '\s+') word_count
FROM articles;

SELECT data->>'id', regexp_count(data->'fields'->>'bodyText', '\s+') word_count
FROM guardian_articles;
