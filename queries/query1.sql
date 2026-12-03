SELECT data->'headline'->>'main' AS title, (
    SELECT string_agg(name, ', ')
    FROM jsonb_array_elements_text(data->'author'->'names') AS name
  ) AS authors
FROM articles
WHERE jsonb_typeof(data->'author'->'names') = 'array' AND (data->'topics') ? 'Lebensmittel';

SELECT data->'fields'->>'headline' AS title, data->>'webPublicationDate' AS date
FROM guardian_articles
WHERE data->>'sectionName' = 'Technology';
