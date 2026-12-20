INSERT INTO authors (name, external_id, bio, url)
SELECT DISTINCT tags."webTitle", tags.id, tags.bio, tags."webUrl"
FROM guardian_articles, jsonb_to_recordset(data->'tags') as tags(
	id text,
	bio text,
	"type" text,
	"webUrl" text,
	"webTitle" text
)
WHERE "type" = 'contributor';
