\set q 'Italien'

SELECT (data->>'id')::uuid id, data->'headline'->>'main' headline
FROM articles
WHERE data->'headline'->>'main' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->'headline'->>'social' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->>'text' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%';


\set q 'Italy'

SELECT data->>'id' id, data->'fields'->>'headline' headline
FROM guardian_articles
WHERE data->'fields'->>'headline' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->'fields'->>'bodyText' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%';
