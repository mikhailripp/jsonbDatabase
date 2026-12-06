SELECT topic, array_agg((data->>'id')::uuid)
FROM articles, jsonb_array_elements_text(data->'topics') topic
GROUP BY topic
;

SELECT data->>'sectionId' section, array_agg(data->>'id')
FROM guardian_articles
GROUP BY data->>'sectionId'
;
