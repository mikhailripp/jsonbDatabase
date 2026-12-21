-- case 1: array_extract_guardian
\if :case = 1
SELECT data->>'id', ARRAY(SELECT DISTINCT (t->>'webTitle') COLLATE "C" FROM jsonb_array_elements(data->'tags') t WHERE t->>'type' = 'keyword' ORDER BY 1) FROM guardian_articles;
-- case 2: array_extract_spiegel
\elif :case = 2
SELECT data->>'id', ARRAY(SELECT DISTINCT (t.topic) COLLATE "C" FROM jsonb_array_elements_text(data->'topics') t(topic) ORDER BY 1) FROM articles;
-- case 3: authors_with_most_versatility_guardian
\elif :case = 3
SELECT tag->>'webTitle' AS author, count(DISTINCT data->>'sectionName') AS topics_count,
  count(*) AS articles_number
FROM guardian_articles, jsonb_array_elements(data->'tags') AS tag
WHERE tag->>'type' = 'contributor'
GROUP BY author
ORDER BY topics_count DESC, articles_number DESC;
-- case 4: authors_with_most_versatility_spiegel
\elif :case = 4
SELECT author, count(DISTINCT data->'breadcrumbs'->>1) AS topics_count,
  count(*) AS articles_number
FROM articles, jsonb_array_elements_text(data->'author'->'names') AS author
GROUP BY author
ORDER BY topics_count DESC, articles_number DESC;
-- case 5: avg_num_topics_guardian
\elif :case = 5
SELECT data->>'sectionName', count(*), avg((SELECT count(DISTINCT t->>'webTitle') FROM jsonb_array_elements(data->'tags') t WHERE t->>'type' = 'keyword')) FROM guardian_articles GROUP BY 1 ORDER BY 3 DESC;
-- case 6: avg_num_topics_spiegel
\elif :case = 6
SELECT data->>'channel', count(*), avg((SELECT count(DISTINCT t.topic) FROM jsonb_array_elements_text(data->'topics') t(topic))) FROM articles GROUP BY 1 ORDER BY 3 DESC;
-- case 7: extra_length_by_category_guardian
\elif :case = 7
SELECT data->>'sectionName', avg(char_length(data->'fields'->>'bodyText')) FROM guardian_articles GROUP BY 1;
-- case 8: extra_length_by_category_spiegel
\elif :case = 8
SELECT data->>'subchannel', avg(char_length(data->>'text')) FROM articles GROUP BY 1;
-- case 9: extra_longest_by_month_guardian
\elif :case = 9
SELECT DISTINCT ON (month) month, id, chars FROM (
    SELECT date_trunc('month', (data->>'webPublicationDate')::timestamptz) AS month,
           data->>'id' AS id, char_length(data->'fields'->>'bodyText') AS chars FROM guardian_articles
) AS lengths WHERE month IS NOT NULL AND chars IS NOT NULL
ORDER BY month, chars DESC, id;
-- case 10: extra_longest_by_month_spiegel
\elif :case = 10
SELECT DISTINCT ON (month) month, id, chars FROM (
    SELECT date_trunc('month', (data->>'date_published')::timestamptz) AS month,
           data->>'id' AS id, char_length(data->>'text') AS chars FROM articles
) AS lengths WHERE month IS NOT NULL AND chars IS NOT NULL
ORDER BY month, chars DESC, id;
-- case 11: extra_tag_distribution_guardian
\elif :case = 11
SELECT (SELECT count(DISTINCT t->>'webTitle') FROM jsonb_array_elements(data->'tags') t WHERE t->>'type' = 'keyword'), count(*) FROM guardian_articles GROUP BY 1 ORDER BY 1;
-- case 12: extra_tag_distribution_spiegel
\elif :case = 12
SELECT (SELECT count(DISTINCT t.topic) FROM jsonb_array_elements_text(data->'topics') t(topic)), count(*) FROM articles GROUP BY 1 ORDER BY 1;
-- case 13: group_authors_guardian
\elif :case = 13
SELECT t->>'webTitle', count(*) FROM guardian_articles, jsonb_array_elements(data->'tags') t WHERE t->>'type' = 'contributor' GROUP BY 1;
-- case 14: group_authors_spiegel
\elif :case = 14
SELECT t.name, count(*) FROM articles, jsonb_array_elements_text(data->'author'->'names') t(name) GROUP BY 1;
-- case 15: group_topics_guardian
\elif :case = 15
SELECT topic, array_agg(id ORDER BY id COLLATE "C") FROM (SELECT DISTINCT t->>'webTitle' AS topic, data->>'id' AS id FROM guardian_articles, jsonb_array_elements(data->'tags') t WHERE t->>'type' = 'keyword') q GROUP BY topic;
-- case 16: group_topics_spiegel
\elif :case = 16
SELECT topic, array_agg(id ORDER BY id COLLATE "C") FROM (SELECT DISTINCT t.topic AS topic, data->>'id' AS id FROM articles, jsonb_array_elements_text(data->'topics') t(topic)) q GROUP BY topic;
-- case 17: popular_hours_guardian
\elif :case = 17
SELECT extract(hour FROM (data->>'webPublicationDate')::timestamptz)::int AS pub_hour,
  count(*) AS count_articles
FROM guardian_articles
GROUP BY pub_hour
ORDER BY pub_hour;
-- case 18: popular_hours_spiegel
\elif :case = 18
SELECT extract(hour FROM (data->>'date_published')::timestamptz)::int AS pub_hour, count(*) AS count_articles
FROM articles
GROUP BY pub_hour
ORDER BY pub_hour;
-- case 19: pubdate_guardian
\elif :case = 19
SELECT
	date_trunc(
		(ARRAY['day', 'week'])[1 + :variant], (data->>'webPublicationDate')::timestamptz
	) date_published,
	array_agg(data->>'id' ORDER BY (data->>'id') COLLATE "C") articles
FROM guardian_articles
GROUP BY date_trunc((ARRAY['day', 'week'])[1 + :variant], (data->>'webPublicationDate')::timestamptz);
-- case 20: pubdate_spiegel
\elif :case = 20
SELECT
	date_trunc(
		(ARRAY['day', 'week'])[1 + :variant], (data->>'date_published')::timestamptz
	) date_published,
	array_agg(data->>'id' ORDER BY (data->>'id') COLLATE "C") articles
FROM articles
GROUP BY date_trunc((ARRAY['day', 'week'])[1 + :variant], (data->>'date_published')::timestamptz);
-- case 21: search_fulltext_guardian
\elif :case = 21
SELECT data->>'id' id, data->'fields'->>'headline' headline
FROM guardian_articles
WHERE data->'fields'->>'headline' ILIKE '%' || replace(replace(replace((ARRAY['Italy', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->'fields'->>'bodyText' ILIKE '%' || replace(replace(replace((ARRAY['Italy', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%';
-- case 22: search_fulltext_spiegel
\elif :case = 22
SELECT data->>'id' id, data->'headline'->>'main' headline
FROM articles
WHERE data->'headline'->>'main' ILIKE '%' || replace(replace(replace((ARRAY['Italien', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->'headline'->>'social' ILIKE '%' || replace(replace(replace((ARRAY['Italien', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%'
   OR data->>'text' ILIKE '%' || replace(replace(replace((ARRAY['Italien', 'Gaza'])[1 + :variant], '\', '\\'), '%', '\%'), '_', '\_') || '%';
-- case 23: search_regex_guardian
\elif :case = 23
SELECT data->>'id' id, data->'fields'->>'headline' headline
FROM guardian_articles
WHERE data->'fields'->>'headline' ~* (ARRAY['(Gaza|Italy)', '(Gaza|Ukraine)'])[1 + :variant]
   OR data->'fields'->>'bodyText' ~* (ARRAY['(Gaza|Italy)', '(Gaza|Ukraine)'])[1 + :variant];
-- case 24: search_regex_spiegel
\elif :case = 24
SELECT data->>'id' id, data->'headline'->>'main' headline
FROM articles
WHERE data->'headline'->>'main' ~* (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant]
   OR data->'headline'->>'social' ~* (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant]
   OR data->>'text' ~* (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant];
-- case 25: sentence_count_guardian
\elif :case = 25
SELECT data->>'id', regexp_count(
	data->'fields'->>'bodyText', '[A-Z][^.!?]*[.!?]'
) sentence_count
FROM guardian_articles;
-- case 26: sentence_count_spiegel
\elif :case = 26
SELECT data->>'id',
    regexp_count(data->>'text', '[A-ZÄÖÜ][^.!?]*[.!?]') sentence_count
FROM articles;
-- case 27: simple_filtering_guardian
\elif :case = 27
SELECT data->>'id' AS id
FROM guardian_articles
WHERE data->>'sectionId' = (ARRAY['technology', 'world', 'law'])[1 + :variant];
-- case 28: simple_filtering_spiegel
\elif :case = 28
SELECT data->>'id' AS id
FROM articles
WHERE data->>'subchannel' = (ARRAY['default', 'Deutschland', 'Fernweh'])[1 + :variant];
-- case 29: string_occurences_guardian
\elif :case = 29
SELECT
  data->>'id' AS id,
  data->'fields'->>'headline' AS headline,
  regexp_count(data->'fields'->>'bodyText', (ARRAY['(USA|computer)', '(Gaza|Ukraine)'])[1 + :variant], 1, 'i') AS occurrences
FROM guardian_articles
WHERE data->'fields'->>'bodyText' != ''
  AND regexp_count(data->'fields'->>'bodyText', (ARRAY['(USA|computer)', '(Gaza|Ukraine)'])[1 + :variant], 1, 'i') > 0;
-- case 30: string_occurences_spiegel
\elif :case = 30
SELECT
  data->>'id' AS id,
  data->'headline'->>'main' AS headline,
  regexp_count(data->>'text', (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant], 1, 'i') AS occurrences
FROM articles
WHERE data->>'text' != ''
  AND regexp_count(data->>'text', (ARRAY['(Gaza|Italien)', '(Gaza|Deutschland)'])[1 + :variant], 1, 'i') > 0;
-- case 31: string_occurrences_guardian
\elif :case = 31
SELECT data->>'id', (length(lower(data->'fields'->>'bodyText')) - length(replace(lower(data->'fields'->>'bodyText'), lower((ARRAY['Italy', 'Gaza'])[1 + :variant]), ''))) / length((ARRAY['Italy', 'Gaza'])[1 + :variant]) AS occurrences FROM guardian_articles;
-- case 32: string_occurrences_spiegel
\elif :case = 32
SELECT data->>'id', (length(lower(data->>'text')) - length(replace(lower(data->>'text'), lower((ARRAY['Italien', 'Gaza'])[1 + :variant]), ''))) / length((ARRAY['Italien', 'Gaza'])[1 + :variant]) AS occurrences FROM articles;
-- case 33: text_length_guardian
\elif :case = 33
SELECT data->>'id', char_length(data->'fields'->>'bodyText') FROM guardian_articles;
-- case 34: text_length_spiegel
\elif :case = 34
SELECT data->>'id', char_length(data->>'text')
FROM articles;
-- case 35: word_count_guardian
\elif :case = 35
SELECT data->>'id', regexp_count(data->'fields'->>'bodyText', '\S+') word_count
FROM guardian_articles;
-- case 36: word_count_spiegel
\elif :case = 36
SELECT data->>'id', regexp_count(data->>'text', '\S+') AS word_count
FROM articles;
-- case 37: word_sentences_count_guardian
\elif :case = 37
SELECT
  data->>'id' AS id,
  data->'fields'->>'headline' AS title,
  regexp_count(data->'fields'->>'bodyText', '\S+') AS word_count,
  regexp_count(data->'fields'->>'bodyText', '[.!?]+') AS sentence_count
FROM guardian_articles
WHERE data->'fields'->>'bodyText' <> '';
-- case 38: word_sentences_count_spiegel
\elif :case = 38
SELECT
  data->>'id' AS id,
  data->'headline'->>'main' AS headline,
  regexp_count(data->>'text', '\S+') AS word_count,
  regexp_count(data->>'text', '[.!?]+') AS sentence_count
FROM articles
WHERE data->>'text' <> '';
\else
SELECT 1 / 0;
\endif
