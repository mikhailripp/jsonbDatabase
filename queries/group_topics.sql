SELECT topic, array_agg((data->>'id')::uuid)
FROM articles, jsonb_array_elements_text(data->'topics') topic
GROUP BY topic
;
