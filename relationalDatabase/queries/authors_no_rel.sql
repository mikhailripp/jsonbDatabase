-- Authors who published at least one article and never shared an article with
-- another author. The anti-join is natural with article_authors; on JSONB it
-- would require expanding every article's author list and regrouping.
SELECT authors.author_id, authors.name
FROM authors
WHERE EXISTS (
    SELECT 1
    FROM article_authors own
    WHERE own.author_id = authors.author_id
)
AND NOT EXISTS (
    SELECT 1
    FROM article_authors own
    JOIN article_authors peer
      ON peer.article_id = own.article_id
     AND peer.author_id <> own.author_id
    WHERE own.author_id = authors.author_id
)
ORDER BY authors.name, authors.author_id;
