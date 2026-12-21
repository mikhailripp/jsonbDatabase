-- Run with psql before and after optimize.sql, outside the timed suite.
EXPLAIN (ANALYZE, BUFFERS)
SELECT a.external_id
FROM articles_rel a JOIN publishers p USING (publisher_id)
WHERE p.name = 'spiegel' AND a.subchannel = 'Fernweh';

EXPLAIN (ANALYZE, BUFFERS)
SELECT a.external_id
FROM articles_rel a JOIN publishers p USING (publisher_id)
WHERE p.name = 'spiegel' AND a.subchannel = 'default';

EXPLAIN (ANALYZE, BUFFERS)
SELECT a.external_id
FROM articles_rel a JOIN publishers p USING (publisher_id)
JOIN sections s USING (section_id)
WHERE p.name = 'guardian' AND s.name = 'Law';
