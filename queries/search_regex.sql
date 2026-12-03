\set q '(Gaza|Italien)'

SELECT (data->>'id')::uuid id, data->'headline'->>'main' headline
FROM articles
WHERE data->'headline'->>'main' ~* :'q'
   OR data->'headline'->>'social' ~* :'q'
   OR data->>'text' ~* :'q';
