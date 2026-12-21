-- rank authors on how much they wrote to a topic in comparision to other
-- authors
--
-- complicated on jsonb because we correlate data form unrelated articles and
-- therefore documents.
SELECT
	topics.topic,
	authors.name author,
	COUNT(*) authored,
	sum(COUNT(*)) OVER (PARTITION BY topics.topic) total,
	dense_rank() OVER (PARTITION BY topics.topic ORDER BY COUNT(*) DESC) top_abs,
	cume_dist() OVER (PARTITION BY topics.topic ORDER BY COUNT(*) DESC) top_rel
FROM articles_rel
JOIN article_authors USING (article_id)
JOIN authors USING (author_id)
JOIN article_topics USING (article_id)
JOIN topics USING (topic_id)
GROUP BY authors.name, topics.topic;
