\set q 'Italien'

SELECT (data->>'id')::uuid id, data->'headline'->>'main' headline
FROM articles
WHERE data->'headline'->>'main' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->'headline'->>'social' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->>'text' ILIKE '%' || replace(replace(replace(:'q', '\', '\\'), '%', '\%'), '_', '\_') || '%';
