BEGIN;
CREATE INDEX pgbench_spiegel_subchannel_idx ON articles ((data->>'subchannel'));
CREATE INDEX pgbench_guardian_section_idx ON guardian_articles ((data->>'sectionId'));
ANALYZE articles;
ANALYZE guardian_articles;
COMMIT;
