SELECT topics.topic, array_agg(articles_rel.external_id) AS articles
FROM topics
JOIN article_topics ON article_topics.topic_id = topics.topic_id
JOIN articles_rel ON articles_rel.article_id = article_topics.article_id
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
GROUP BY topics.topic_id, topics.topic;

SELECT topics.topic, array_agg(articles_rel.external_id) AS articles
FROM topics
JOIN article_topics ON article_topics.topic_id = topics.topic_id
JOIN articles_rel ON articles_rel.article_id = article_topics.article_id
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
GROUP BY topics.topic_id, topics.topic;