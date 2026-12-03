SELECT (data->>'id')::uuid, char_length(data->>'text')
FROM articles;
