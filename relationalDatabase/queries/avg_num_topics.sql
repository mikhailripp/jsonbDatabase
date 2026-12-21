-- Average number of topics per article within each section. Zero-topic
-- articles remain in the denominator through the LEFT JOIN.
-- The Guardian JSONB original counted every tag, including contributors; the
-- relational version counts keyword topics from article_topics.
WITH per_article AS (
    SELECT articles_rel.article_id,
           articles_rel.section_id,
           count(article_topics.topic_id) AS topic_count
    FROM articles_rel
    JOIN publishers USING (publisher_id)
    LEFT JOIN article_topics USING (article_id)
    WHERE publishers.name = 'spiegel'
    GROUP BY articles_rel.article_id, articles_rel.section_id
)
SELECT sections.name AS section,
       count(*) AS count_articles,
       avg(topic_count)::numeric AS average_topics_num
FROM per_article
JOIN sections USING (section_id)
GROUP BY sections.section_id, sections.name
ORDER BY average_topics_num DESC;

WITH per_article AS (
    SELECT articles_rel.article_id,
           articles_rel.section_id,
           count(article_topics.topic_id) AS topic_count
    FROM articles_rel
    JOIN publishers USING (publisher_id)
    LEFT JOIN article_topics USING (article_id)
    WHERE publishers.name = 'guardian'
    GROUP BY articles_rel.article_id, articles_rel.section_id
)
SELECT sections.name AS section,
       count(*) AS count_articles,
       avg(topic_count)::numeric AS average_topics_num
FROM per_article
JOIN sections USING (section_id)
GROUP BY sections.section_id, sections.name
ORDER BY average_topics_num DESC;
