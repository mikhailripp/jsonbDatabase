SELECT (data->>'id')::uuid,
    regexp_count(data->>'text', '[A-ZÄÖÜ][^.!?]*[.!?]') AS sentence_count
FROM articles;