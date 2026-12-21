-- collaboration distance
-- similar to the Erdős number we measure the collaboration distance between
-- authors

EXPLAIN -- actually nevermind, this computes every path between any two authors
	-- and needs some optimization before it is any good.
	-- the only thing this does is preventing cycles and that still results
	-- in all non-cyclic path beeing calculated (which is at least finit)
	-- maybe this is more of a graph database problem

WITH RECURSIVE
direct_peers (author_id, peer_id) AS (
	SELECT author.author_id, peer.author_id
	FROM article_authors author
	JOIN article_authors peer ON (
		peer.article_id = author.article_id
		AND peer.author_id != author.author_id
	)
),
peers (author_id, peer_id, pathvec) AS (
	SELECT author_id, peer_id, ARRAY[author_id, peer_id]
	FROM direct_peers
	--WHERE author_id = 962
	UNION ALL
	SELECT author.author_id, peer.peer_id, pathvec || peer.author_id
	FROM peers author
	JOIN direct_peers peer ON (
		peer.author_id = author.peer_id
		AND peer.peer_id != all(pathvec)
	)
	--WHERE array_length(pathvec, 1) <= 3
)
SELECT author_id, author_id, 0 dist
FROM article_authors
UNION ALL
SELECT author_id, peer_id, min(array_length(pathvec, 1)) - 1 dist
FROM peers
GROUP BY author_id, peer_id;
