--SELECT breadcrumbs
--FROM articles, jsonb_to_record(data) x(breadcrumbs text[])
--; -- tps = 1.751311

SELECT array(SELECT * FROM jsonb_array_elements_text(data->'breadcrumbs'))
FROM articles
; -- tps = 1.699141
