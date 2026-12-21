-- Authors ranked by the number of different sections they published in.
-- The JSONB original counted distinct breadcrumbs[1], which is the channel;
-- here the equivalent normalized value is sections.name.
SELECT authors.name AS author,
       count(DISTINCT articles_rel.section_id) AS topics_count,
       count(*) AS articles_number
FROM article_authors
JOIN authors USING (author_id)
JOIN articles_rel USING (article_id)
JOIN publishers USING (publisher_id)
WHERE publishers.name = 'spiegel'
GROUP BY authors.name
ORDER BY topics_count DESC, articles_number DESC;

SELECT authors.name AS author,
       count(DISTINCT articles_rel.section_id) AS topics_count,
       count(*) AS articles_number
FROM article_authors
JOIN authors USING (author_id)
JOIN articles_rel USING (article_id)
JOIN publishers USING (publisher_id)
WHERE publishers.name = 'guardian'
GROUP BY authors.name
ORDER BY topics_count DESC, articles_number DESC;
