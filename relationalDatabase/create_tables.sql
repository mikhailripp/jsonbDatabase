CREATE TABLE article(
    article_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    external_id TEXT,
    section_id BIGINT REFERENCES section,
    intro TEXT,
    text TEXT,
    published_at TIMESTAMPZ,
    created_at TIMESTAMPZ,
    modified_at TIMESTAMPZ,
    headline TEXT,
    alt_headline TEXT,
    url TEXT
);

CREATE TABLE author(
    author_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name TEXT,
    abbreviation TEXT
);

CREATE TABLE article_author(
    article_id BIGINT REFERENCES article,
    author_id BIGINT REFERENCES author,
    PRIMARY KEY(article_id, author_id)
);

CREATE TABLE article_topic(
    article_id BIGINT REFERENCES article,
    topic TEXT,
    PRIMARY KEY(article_id, topic)
);

