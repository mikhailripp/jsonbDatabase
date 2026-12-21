-- In general strings are stored using the text datatype, because in pg it is
-- implemented the same as varchar(n) but without the arbitrary length limit

-- Spiegel's `.author.abbreviation' doesn't contain data with a consistent
-- meaning and has therefore been left out

-- text columns can be empty or NULL, empty often does not indicate a clear
-- meaning. NULL is choosen for data that is not applicable or does not exist.
-- Therefore checks are added that prevent empty strings as values.


-- As we merge 2 datasets into one, we want to know the source.
-- This is not an enum as adding additional datasets is a possibility.
CREATE TABLE publishers (
	publisher_id bigint PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	name text UNIQUE NOT NULL CHECK (name <> '')
);

-- Even though departments only have a single value, they are logically their
-- own entity. This also gives us the possibility to add new columns should the
-- need arise.
CREATE TABLE departments (
	department_id bigint PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	name text UNIQUE NOT NULL CHECK (name <> '')
);

CREATE TABLE authors (
	author_id bigint PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	-- full name
	--
	-- Handling name parts is a pain (especially when handling
	-- names for other cultures that don't do name parts) so we store the
	-- full name.
	-- Additionally only the guardian dump has the names split.
	--
	-- This field is not unique as there might be multiple authors with the
	-- same name.
	name text NOT NULL CHECK (name <> ''),


	-- not present in the spiegel dump, therefore may be NULL
	external_id text UNIQUE CHECK (external_id <> ''),
	bio text CHECK (bio <> ''),
	-- while this is an URL, we don't do computations etc with it so the
	-- text datatype is good enough. No need to define an URL datatype.
	url text UNIQUE CHECK (url <> '')
);

CREATE TABLE sections (
	section_id bigint PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	name text NOT NULL CHECK (name <> ''),
	publisher_id bigint NOT NULL REFERENCES publishers,
	-- the same section name at different publishers might be a
	-- semantically different section
	UNIQUE (name, publisher_id)
);


CREATE TABLE articles_rel (
	article_id bigint PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	publisher_id bigint NOT NULL REFERENCES publishers,

	-- while spiegel uses uuids for this, guardian uses freeform strings
	external_id text NOT NULL CHECK (external_id <> ''),

	section_id bigint REFERENCES sections,
	subchannel text CHECK (subchannel <> ''),
	intro text CHECK (intro <> ''),
	content text CHECK (content <> ''),
	published_at timestamptz,
	created_at timestamptz,
	modified_at timestamptz,
	headline text CHECK (headline <> ''),
	alt_headline text CHECK (alt_headline <> ''),
	url text CHECK (url <> '')
);

-- article -- author is an n:m-relationship
CREATE TABLE article_authors (
	article_id bigint REFERENCES articles_rel,
	author_id bigint REFERENCES authors,
	PRIMARY KEY (article_id, author_id)
);

CREATE TABLE topics (
	topic_id bigint PRIMARY KEY GENERATED ALWAYS AS IDENTITY,
	topic text UNIQUE NOT NULL CHECK (topic <> '')
);

CREATE TABLE article_topics (
	article_id bigint REFERENCES articles_rel,
	topic_Id bigint REFERENCES topics,
	PRIMARY KEY (article_id, topic_id)
);
