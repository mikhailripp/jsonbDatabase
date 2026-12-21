--SELECT breadcrumbs
--FROM articles, jsonb_to_record(data) x(breadcrumbs text[])
--; -- tps = 1.751311

SELECT array(SELECT * FROM jsonb_array_elements_text(data->'breadcrumbs'))
FROM articles
; -- tps = 1.699141

SELECT array(SELECT * FROM jsonb_array_elements_text(data->'breadcrumbs'))
FROM guardian_articles
; -- tps = 1.699141

SELECT
	data->>'id' id,
	array(
		SELECT tag #>> '{}'
		FROM jsonb_path_query(data, '$.tags[*].id') tag
	) tags
FROM guardian_articles;
