-- case 1: array_extract_guardian
\if :case = 1
SELECT a.external_id, ARRAY(SELECT t.topic FROM article_topics at JOIN topics t USING (topic_id) WHERE at.article_id = a.article_id ORDER BY t.topic COLLATE "C") FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'guardian';
-- case 2: array_extract_spiegel
\elif :case = 2
SELECT a.external_id, ARRAY(SELECT t.topic FROM article_topics at JOIN topics t USING (topic_id) WHERE at.article_id = a.article_id ORDER BY t.topic COLLATE "C") FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'spiegel';
-- case 3: authors_with_most_versatility_guardian
\elif :case = 3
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
-- case 4: authors_with_most_versatility_spiegel
\elif :case = 4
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
-- case 5: avg_num_topics_guardian
\elif :case = 5
SELECT s.name, count(*), avg((SELECT count(*) FROM article_topics at WHERE at.article_id = a.article_id)) FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN sections s USING (section_id) WHERE p.name = 'guardian' GROUP BY s.name ORDER BY 3 DESC;
-- case 6: avg_num_topics_spiegel
\elif :case = 6
SELECT s.name, count(*), avg((SELECT count(*) FROM article_topics at WHERE at.article_id = a.article_id)) FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN sections s USING (section_id) WHERE p.name = 'spiegel' GROUP BY s.name ORDER BY 3 DESC;
-- case 7: extra_length_by_category_guardian
\elif :case = 7
SELECT s.name, avg(char_length(coalesce(a.content, ''))) FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN sections s USING (section_id) WHERE p.name = 'guardian' GROUP BY 1;
-- case 8: extra_length_by_category_spiegel
\elif :case = 8
SELECT a.subchannel, avg(char_length(coalesce(a.content, ''))) FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN sections s USING (section_id) WHERE p.name = 'spiegel' GROUP BY 1;
-- case 9: extra_longest_by_month_guardian
\elif :case = 9
SELECT DISTINCT ON (month) date_trunc('month', a.published_at) AS month, a.external_id, char_length(coalesce(a.content, '')) AS chars FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'guardian' AND a.published_at IS NOT NULL ORDER BY month, chars DESC, a.external_id;
-- case 10: extra_longest_by_month_spiegel
\elif :case = 10
SELECT DISTINCT ON (month) date_trunc('month', a.published_at) AS month, a.external_id, char_length(coalesce(a.content, '')) AS chars FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'spiegel' AND a.published_at IS NOT NULL ORDER BY month, chars DESC, a.external_id;
-- case 11: extra_tag_distribution_guardian
\elif :case = 11
SELECT (SELECT count(*) FROM article_topics at WHERE at.article_id = a.article_id), count(*) FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'guardian' GROUP BY 1 ORDER BY 1;
-- case 12: extra_tag_distribution_spiegel
\elif :case = 12
SELECT (SELECT count(*) FROM article_topics at WHERE at.article_id = a.article_id), count(*) FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'spiegel' GROUP BY 1 ORDER BY 1;
-- case 13: group_authors_guardian
\elif :case = 13
SELECT au.name, count(*) FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN article_authors aa USING (article_id) JOIN authors au USING (author_id) WHERE p.name = 'guardian' GROUP BY au.name;
-- case 14: group_authors_spiegel
\elif :case = 14
SELECT au.name, count(*) FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN article_authors aa USING (article_id) JOIN authors au USING (author_id) WHERE p.name = 'spiegel' GROUP BY au.name;
-- case 15: group_topics_guardian
\elif :case = 15
SELECT t.topic, array_agg(a.external_id ORDER BY a.external_id COLLATE "C") FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN article_topics at USING (article_id) JOIN topics t USING (topic_id) WHERE p.name = 'guardian' GROUP BY t.topic;
-- case 16: group_topics_spiegel
\elif :case = 16
SELECT t.topic, array_agg(a.external_id ORDER BY a.external_id COLLATE "C") FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN article_topics at USING (article_id) JOIN topics t USING (topic_id) WHERE p.name = 'spiegel' GROUP BY t.topic;
-- case 17: popular_hours_guardian
\elif :case = 17
SELECT extract(hour FROM articles_rel.published_at)::int AS pub_hour,
       count(*) AS count_articles
FROM articles_rel
JOIN publishers USING (publisher_id)
WHERE publishers.name = 'guardian'
GROUP BY pub_hour
ORDER BY pub_hour;
-- case 18: popular_hours_spiegel
\elif :case = 18
SELECT extract(hour FROM articles_rel.published_at)::int AS pub_hour,
       count(*) AS count_articles
FROM articles_rel
JOIN publishers USING (publisher_id)
WHERE publishers.name = 'spiegel'
GROUP BY pub_hour
ORDER BY pub_hour;
-- case 19: pubdate_guardian
\elif :case = 19
SELECT
    date_trunc((ARRAY['day', 'week'])[1 + :variant], articles_rel.published_at) AS date_published,
    array_agg(articles_rel.external_id ORDER BY articles_rel.external_id COLLATE "C") AS articles
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
GROUP BY date_trunc((ARRAY['day', 'week'])[1 + :variant], articles_rel.published_at);
-- case 20: pubdate_spiegel
\elif :case = 20
SELECT
    date_trunc((ARRAY['day', 'week'])[1 + :variant], articles_rel.published_at) AS date_published,
    array_agg(articles_rel.external_id ORDER BY articles_rel.external_id COLLATE "C") AS articles
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
GROUP BY date_trunc((ARRAY['day', 'week'])[1 + :variant], articles_rel.published_at);
-- case 21: search_fulltext_guardian
\elif :case = 21
SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND (
      articles_rel.headline ILIKE '%' || replace(replace(replace((ARRAY['Italy', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
      OR articles_rel.content ILIKE '%' || replace(replace(replace((ARRAY['Italy', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
  );
-- case 22: search_fulltext_spiegel
\elif :case = 22
SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND (
      articles_rel.headline ILIKE '%' || replace(replace(replace((ARRAY['Italien', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
      OR articles_rel.alt_headline ILIKE '%' || replace(replace(replace((ARRAY['Italien', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
      OR articles_rel.content ILIKE '%' || replace(replace(replace((ARRAY['Italien', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
  );
-- case 23: search_regex_guardian
\elif :case = 23
SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND (
      articles_rel.headline ~* (ARRAY['(Gaza|Italy)', '(Gaza|Ukraine)'])[1 + :variant]
      OR articles_rel.content ~* (ARRAY['(Gaza|Italy)', '(Gaza|Ukraine)'])[1 + :variant]
  );
-- case 24: search_regex_spiegel
\elif :case = 24
SELECT articles_rel.external_id AS id, articles_rel.headline
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND (
      articles_rel.headline ~* (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant]
      OR articles_rel.alt_headline ~* (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant]
      OR articles_rel.content ~* (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant]
  );
-- case 25: sentence_count_guardian
\elif :case = 25
SELECT
    articles_rel.external_id AS id,
    regexp_count(COALESCE(articles_rel.content, ''), '[A-Z][^.!?]*[.!?]') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian';
-- case 26: sentence_count_spiegel
\elif :case = 26
SELECT
    articles_rel.external_id AS id,
    regexp_count(COALESCE(articles_rel.content, ''), '[A-ZÄÖÜ][^.!?]*[.!?]') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel';
-- case 27: simple_filtering_guardian
\elif :case = 27
SELECT a.external_id FROM articles_rel a JOIN publishers p USING (publisher_id) JOIN sections s USING (section_id) WHERE p.name = 'guardian' AND s.name = (ARRAY['Technology', 'World news', 'Law'])[1 + :variant];
-- case 28: simple_filtering_spiegel
\elif :case = 28
SELECT a.external_id FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'spiegel' AND a.subchannel = (ARRAY['default', 'Deutschland', 'Fernweh'])[1 + :variant];
-- case 29: string_occurences_guardian
\elif :case = 29
SELECT
    articles_rel.external_id AS id,
    articles_rel.headline,
    regexp_count(articles_rel.content, (ARRAY['(USA|computer)', '(Gaza|Ukraine)'])[1 + :variant], 1, 'i') AS occurrences
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND regexp_count(articles_rel.content, (ARRAY['(USA|computer)', '(Gaza|Ukraine)'])[1 + :variant], 1, 'i') > 0;
-- case 30: string_occurences_spiegel
\elif :case = 30
SELECT
    articles_rel.external_id AS id,
    articles_rel.headline,
    regexp_count(articles_rel.content, (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant], 1, 'i') AS occurrences
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND regexp_count(articles_rel.content, (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant], 1, 'i') > 0;
-- case 31: string_occurrences_guardian
\elif :case = 31
SELECT a.external_id, (length(lower(coalesce(a.content, ''))) - length(replace(lower(coalesce(a.content, '')), lower((ARRAY['Italy', 'Gaza'])[1 + :variant]), ''))) / length((ARRAY['Italy', 'Gaza'])[1 + :variant]) AS occurrences FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'guardian';
-- case 32: string_occurrences_spiegel
\elif :case = 32
SELECT a.external_id, (length(lower(coalesce(a.content, ''))) - length(replace(lower(coalesce(a.content, '')), lower((ARRAY['Italien', 'Gaza'])[1 + :variant]), ''))) / length((ARRAY['Italien', 'Gaza'])[1 + :variant]) AS occurrences FROM articles_rel a JOIN publishers p USING (publisher_id) WHERE p.name = 'spiegel';
-- case 33: text_length_guardian
\elif :case = 33
SELECT articles_rel.external_id AS id, char_length(COALESCE(articles_rel.content, '')) AS text_length
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian';
-- case 34: text_length_spiegel
\elif :case = 34
SELECT articles_rel.external_id AS id, char_length(COALESCE(articles_rel.content, '')) AS text_length
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel';
-- case 35: word_count_guardian
\elif :case = 35
SELECT articles_rel.external_id AS id, regexp_count(COALESCE(articles_rel.content, ''), '\S+') AS word_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian';
-- case 36: word_count_spiegel
\elif :case = 36
SELECT articles_rel.external_id AS id, regexp_count(COALESCE(articles_rel.content, ''), '\S+') AS word_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel';
-- case 37: word_sentences_count_guardian
\elif :case = 37
SELECT
    articles_rel.external_id AS id,
    articles_rel.headline AS title,
    regexp_count(articles_rel.content, '\S+') AS word_count,
    regexp_count(articles_rel.content, '[.!?]+') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'guardian'
  AND articles_rel.content IS NOT NULL;
-- case 38: word_sentences_count_spiegel
\elif :case = 38
SELECT
    articles_rel.external_id AS id,
    articles_rel.headline,
    regexp_count(articles_rel.content, '\S+') AS word_count,
    regexp_count(articles_rel.content, '[.!?]+') AS sentence_count
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
WHERE publishers.name = 'spiegel'
  AND articles_rel.content IS NOT NULL;
-- case 39: author_topic_rank
\elif :case = 39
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
-- case 40: authors_no_rel
\elif :case = 40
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
-- case 41: collaboration_distance
\elif :case = 41
-- Collaboration distance from one author, bounded to at most three hops.
-- This is a deliberately limited version of the Erdős-number idea: a full
-- all-pairs path search is too expensive for an unbounded benchmark query.

WITH RECURSIVE
edges AS (
    SELECT DISTINCT aa.author_id, peer.author_id AS peer_id
    FROM article_authors aa
    JOIN article_authors peer
      ON peer.article_id = aa.article_id
     AND peer.author_id <> aa.author_id
),
source AS (
    SELECT min(author_id) AS author_id
    FROM authors
    WHERE name = (ARRAY['Peter Ahrens', 'Peter Bradshaw'])[1 + :variant]
),
walk (author_id, depth) AS (
    SELECT author_id, 0 FROM source
    UNION
    SELECT edges.peer_id, walk.depth + 1
    FROM walk
    JOIN edges ON edges.author_id = walk.author_id
    WHERE walk.depth < 3
),
shortest AS (
    SELECT author_id, min(depth) AS distance
    FROM walk
    GROUP BY author_id
)
SELECT authors.name AS author, shortest.distance
FROM shortest
JOIN authors USING (author_id)
WHERE shortest.distance > 0
ORDER BY shortest.distance, authors.name
LIMIT 20;
\else
SELECT 1 / 0;
\endif
