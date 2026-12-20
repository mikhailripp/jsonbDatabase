-- cleanup: spiegel dump contains one dataset twice, therefore the articles
-- database also contains that dataset twice
DELETE FROM articles
USING (
	SELECT ctid, row_number() OVER (PARTITION BY data)
	FROM articles
) dupes
WHERE articles.ctid = dupes.ctid AND dupes.row_number > 1;

INSERT INTO publishers (name)
VALUES ('spiegel');

INSERT INTO departments (name)
SELECT DISTINCT jsonb_array_elements_text(data->'author'->'departments')
FROM articles;

-- For import we assume that spiegel authors with the same name are the same
-- person as there is no way for us to differentiate them.
INSERT INTO authors (name)
SELECT DISTINCT jsonb_array_elements_text(data->'author'->'names')
FROM articles;

INSERT INTO sections (name, publisher_id)
SELECT DISTINCT articles.data->>'channel', publishers.publisher_id
FROM articles, publishers
WHERE publishers.name = 'spiegel';

INSERT INTO articles_rel (
	publisher_id,
	external_id,
	section_id,
	intro,
	content,
	published_at,
	modified_at,
	headline,
	alt_headline,
	url
)
SELECT
	publishers.publisher_id,
	articles.data->>'id',
	sections.section_id,
	NULLIF(articles.data->>'intro', ''),
	NULLIF(articles.data->>'text', ''),
	(articles.data->>'date_published')::timestamptz,
	(articles.data->>'date_modified')::timestamptz,
	articles.data->'headline'->>'main',
	NULLIF(articles.data->'headline'->>'social', ''),
	articles.data->>'url'
FROM
	articles,
	publishers JOIN sections ON (
		sections.publisher_id = publishers.publisher_id
	)
WHERE publishers.name = 'spiegel'
  AND sections.name = data->>'channel';

INSERT INTO article_authors (article_id, author_id)
SELECT articles_rel.article_id, authors.author_id
FROM articles
CROSS JOIN jsonb_array_elements_text(
	articles.data->'author'->'names'
) author_name
JOIN articles_rel ON (articles_rel.external_id = articles.data->>'id')
JOIN authors ON (authors.name = author_name AND authors.external_id IS NULL);
