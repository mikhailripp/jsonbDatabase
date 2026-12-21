-- Collaboration distance from one author, bounded to at most three hops.
-- This is a deliberately limited version of the Erdős-number idea: a full
-- all-pairs path search is too expensive for an unbounded benchmark query.
\set start_author 'Peter Ahrens'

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
    WHERE name = :'start_author'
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
