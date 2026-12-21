SELECT articles_rel.*
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
JOIN sections ON sections.section_id = articles_rel.section_id
WHERE publishers.name = 'spiegel'
  AND articles_rel.subchannel = 'default';

SELECT articles_rel.*
FROM articles_rel
JOIN publishers ON publishers.publisher_id = articles_rel.publisher_id
JOIN sections ON sections.section_id = articles_rel.section_id
WHERE publishers.name = 'guardian'
  AND sections.name = 'Technology';
