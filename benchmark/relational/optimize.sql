BEGIN;
CREATE INDEX rel_bench_publisher_subchannel ON articles_rel (publisher_id, subchannel);
CREATE INDEX rel_bench_publisher_section ON articles_rel (publisher_id, section_id);
ANALYZE articles_rel;
COMMIT;
