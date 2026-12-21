INSERT INTO publishers (name)
VALUES ('guardian');

-- no departments

INSERT INTO authors (name, external_id, bio, url)
SELECT DISTINCT tags."webTitle", tags.id, tags.bio, tags."webUrl"
FROM guardian_articles, jsonb_to_recordset(data->'tags') tags(
	id text,
	bio text,
	"type" text,
	"webUrl" text,
	"webTitle" text
)
WHERE "type" = 'contributor';

INSERT INTO sections (name, publisher_id)
SELECT DISTINCT guardian_articles.data->>'sectionName', publishers.publisher_id
FROM guardian_articles, publishers
WHERE guardian_articles.data->>'sectionName' IS NOT NULL
  AND publishers.name = 'guardian';

INSERT INTO articles_rel (
	publisher_id,
	external_id,
	section_id,
	intro,
	content,
	published_at,
	headline,
	url
)
SELECT
	publishers.publisher_id,
	guardian_articles.data->>'id',
	sections.section_id,
	guardian_articles.data->'fields'->>'trailText',
	NULLIF(guardian_articles.data->'fields'->>'bodyText', ''),
	(guardian_articles.data->>'webPublicationDate')::timestamptz,
	guardian_articles.data->'fields'->>'headline',
	guardian_articles.data->>'webUrl'
FROM
	guardian_articles,
	publishers JOIN sections on (
		sections.publisher_id = publishers.publisher_id
	)
WHERE publishers.name = 'guardian'
  AND sections.name = guardian_articles.data->>'sectionName';

INSERT INTO article_authors (article_id, author_id)
SELECT articles_rel.article_id, authors.author_id
FROM guardian_articles
JOIN jsonb_to_recordset(data->'tags') tags(
	id text,
	"type" text
) ON (tags."type" = 'contributor')
JOIN articles_rel ON (articles_rel.external_id = guardian_articles.data->>'id')
JOIN authors ON (authors.external_id = tags.id);

INSERT INTO topics (topic)
SELECT DISTINCT tags."webTitle"
FROM
	guardian_articles,
	jsonb_to_recordset(data->'tags') tags(
		"type" text,
		"webTitle" text
	)
WHERE "type" = 'keyword'
-- topic already exists (e.g. spiegel)
ON CONFLICT DO NOTHING;

INSERT INTO article_topics (article_id, topic_id)
SELECT DISTINCT articles_rel.article_id, topics.topic_id
FROM guardian_articles
JOIN jsonb_to_recordset(guardian_articles.data->'tags')
    tags("type" text, "webTitle" text)
    ON tags."type" = 'keyword'
JOIN articles_rel
    ON articles_rel.external_id = guardian_articles.data->>'id'
JOIN publishers
    ON publishers.publisher_id = articles_rel.publisher_id
JOIN topics
    ON topics.topic = tags."webTitle"
WHERE publishers.name = 'guardian'
ON CONFLICT DO NOTHING;
