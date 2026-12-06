SELECT (data->>'id')::uuid, regexp_count(data->>'text', '\s+') AS word_count,
FROM articles;