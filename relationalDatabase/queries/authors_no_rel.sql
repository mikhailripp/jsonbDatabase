-- authors that have never collaborated
--
-- this uses a relation between authors and articles, while the document model
-- only has articles with their authors nested somewhere inside
-- and this would require discovering all the other authors
WITH author_articles_agg (author_id, article_ids) AS (
	SELECT author_id, array_agg(article_id)
	FROM article_authors
	GROUP BY author_id
),
collaborations (author1_id, author2_id, collaborations) AS (
	SELECT a1.author_id, a2.author_id, ARRAY(
		SELECT unnest(a1.article_ids)
		INTERSECT
		SELECT unnest(a2.article_ids)
	)
	FROM author_articles_agg a1, author_articles_agg a2
	WHERE a1.author_id < a2.author_id -- remove dupes
)
SELECT author1.name author1, author2.name author2_id
FROM collaborations
JOIN authors author1 ON (author1.author_id = collaborations.author1_id)
JOIN authors author2 ON (author2.author_id = collaborations.author2_id)
WHERE collaborations = '{}';
