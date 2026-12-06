SELECT (data->>'id')::uuid,
    regexp_count(data->>'text', '[A-ZÄÖÜ][^.!?]*[.!?]') sentence_count
FROM articles;

SELECT data->>'id', regexp_count(
	data->'fields'->>'bodyText', '[A-Z][^.!?]*[.!?]'
) sentence_count
FROM guardian_articles;
