SELECT data
FROM articles
WHERE data->>'subchannel' = 'default';
