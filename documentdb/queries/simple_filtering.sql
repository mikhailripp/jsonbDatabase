SELECT data
FROM articles
WHERE data->>'subchannel' = 'default';

SELECT data
FROM guardian_articles
WHERE data->>'sectionId' = 'technology';
