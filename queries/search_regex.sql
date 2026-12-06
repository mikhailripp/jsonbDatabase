\set q '(Gaza|Italien)'

SELECT (data->>'id')::uuid id, data->'headline'->>'main' headline
FROM articles
WHERE data->'headline'->>'main' ~* :'q'
   OR data->'headline'->>'social' ~* :'q'
   OR data->>'text' ~* :'q';


\set q '(Gaza|Italy)'

SELECT data->>'id' id, data->'fields'->>'headline' headline
FROM guardian_articles
WHERE data->'fields'->>'headline' ~* :'q'
   OR data->'fields'->>'bodyText' ~* :'q';
