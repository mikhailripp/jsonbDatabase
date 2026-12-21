#!/usr/bin/env python3
"""Regenerate the checked-in suites; execution uses only the shell runner."""
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
OLD = dict(re.findall(r'^-- case \d+: (\w+)\n\\(?:if|elif) [^\n]+\n(.*?)(?=^-- case |^\\else)', (HERE.parent/'pgbench.sql').read_text(), re.M | re.S))


def bundle(path, cases):
    body = ''.join(f'-- case {i}: {name}\n\\{"if" if i == 1 else "elif"} :case = {i}\n{sql.strip().rstrip(";")};\n' for i, (name, sql) in enumerate(cases.items(), 1))
    path.write_text(body + '\\else\nSELECT 1 / 0;\n\\endif\n', encoding='utf-8')


def build():
    relational, jsonb = {}, {}
    for name, old in OLD.items():
        kind, corpus = name.rsplit('_', 1)
        guardian = corpus == 'guardian'
        arrays = list(dict.fromkeys(re.findall(r'\(ARRAY\[[^\]]+\]\)\[1 \+ :variant\]', old)))
        assert len(arrays) <= 1, name
        arg = arrays[0] if arrays else None
        jtable = 'guardian_articles' if guardian else 'articles'
        jc = "data->'fields'->>'bodyText'" if guardian else "data->>'text'"
        heading = "data->'fields'->>'headline'" if guardian else "data->'headline'->>'main'"
        section = "data->>'sectionName'" if guardian else "data->>'channel'"
        # Guardian section names and IDs map 1:1 in the supplied corpus.
        category = 's.name' if guardian else 'a.subchannel'
        jcategory = section if guardian else "data->>'subchannel'"
        base = 'FROM articles_rel a JOIN publishers p USING (publisher_id)'
        by = f"WHERE p.name = '{corpus}'"
        content = "coalesce(a.content, '')"
        jauth = "jsonb_array_elements(data->'tags') t" if guardian else "jsonb_array_elements_text(data->'author'->'names') t(name)"
        jauthor = "t->>'webTitle'" if guardian else 't.name'
        jcontrib = " WHERE t->>'type' = 'contributor'" if guardian else ''
        jtopics = "jsonb_array_elements(data->'tags') t" if guardian else "jsonb_array_elements_text(data->'topics') t(topic)"
        jtopic = "t->>'webTitle'" if guardian else 't.topic'
        jkeyword = " WHERE t->>'type' = 'keyword'" if guardian else ''
        jcount = f'(SELECT count(DISTINCT {jtopic}) FROM {jtopics}{jkeyword})'
        rcount = '(SELECT count(*) FROM article_topics at WHERE at.article_id = a.article_id)'
        j = old.strip().rstrip(';')
        if kind == 'simple_filtering':
            j = re.sub(r'^SELECT data\b', "SELECT data->>'id' AS id", j)
            if guardian:
                r = f"SELECT a.external_id {base} JOIN sections s USING (section_id) {by} AND s.name = (ARRAY['Technology', 'World news', 'Law'])[1 + :variant]"
            else:
                r = f'SELECT a.external_id {base} {by} AND a.subchannel = {arg}'
        elif kind == 'array_extract':
            j = f"SELECT data->>'id', ARRAY(SELECT DISTINCT {jtopic} FROM {jtopics}{jkeyword} ORDER BY 1 COLLATE \"C\") FROM {jtable}"
            # ORDER BY expression (not an ordinal) to specify collation inside the array.
            j = j.replace(f'SELECT DISTINCT {jtopic}', f'SELECT DISTINCT ({jtopic}) COLLATE "C"').replace('ORDER BY 1 COLLATE "C"', 'ORDER BY 1')
            r = f'SELECT a.external_id, ARRAY(SELECT t.topic FROM article_topics at JOIN topics t USING (topic_id) WHERE at.article_id = a.article_id ORDER BY t.topic COLLATE "C") {base} {by}'
        elif kind == 'group_topics':
            j = f"SELECT topic, array_agg(id ORDER BY id COLLATE \"C\") FROM (SELECT DISTINCT {jtopic} AS topic, data->>'id' AS id FROM {jtable}, {jtopics}{jkeyword}) q GROUP BY topic"
            r = f'SELECT t.topic, array_agg(a.external_id ORDER BY a.external_id COLLATE "C") {base} JOIN article_topics at USING (article_id) JOIN topics t USING (topic_id) {by} GROUP BY t.topic'
        elif kind == 'group_authors':
            j = f'SELECT {jauthor}, count(*) FROM {jtable}, {jauth}{jcontrib} GROUP BY 1'
            r = f'SELECT au.name, count(*) {base} JOIN article_authors aa USING (article_id) JOIN authors au USING (author_id) {by} GROUP BY au.name'
        elif kind == 'avg_num_topics':
            j = f'SELECT {section}, count(*), avg({jcount}) FROM {jtable} GROUP BY 1 ORDER BY 3 DESC'
            r = f'SELECT s.name, count(*), avg({rcount}) {base} JOIN sections s USING (section_id) {by} GROUP BY s.name ORDER BY 3 DESC'
        elif kind == 'extra_tag_distribution':
            j = f'SELECT {jcount}, count(*) FROM {jtable} GROUP BY 1 ORDER BY 1'
            r = f'SELECT {rcount}, count(*) {base} {by} GROUP BY 1 ORDER BY 1'
        elif kind == 'extra_length_by_category':
            j = f'SELECT {jcategory}, avg(char_length({jc})) FROM {jtable} GROUP BY 1'
            r = f'SELECT {category}, avg(char_length({content})) {base} JOIN sections s USING (section_id) {by} GROUP BY 1'
        elif kind == 'extra_longest_by_month':
            r = f"SELECT DISTINCT ON (month) date_trunc('month', a.published_at) AS month, a.external_id, char_length({content}) AS chars {base} {by} AND a.published_at IS NOT NULL ORDER BY month, chars DESC, a.external_id"
        elif kind == 'string_occurrences':
            r = f'SELECT a.external_id, (length(lower({content})) - length(replace(lower({content}), lower({arg}), \'\'))) / length({arg}) AS occurrences {base} {by}'
        else:
            source = (ROOT/'relationalDatabase'/'queries'/f'{kind}.sql').read_text()
            source = re.sub(r'^(?:\\set|--)[^\n]*\n', '', source, flags=re.M)
            pair = [s.strip() for s in source.split(';') if s.strip()]
            assert len(pair) == 2, name
            r = pair[int(guardian)]
            if arg:
                r = re.sub(r":'\w+'", lambda _, value=arg: value, r)
            if kind == 'pubdate':
                j = re.sub(r'array_agg\(data->>\'id\'\)', 'array_agg(data->>\'id\' ORDER BY (data->>\'id\') COLLATE "C")', j)
                r = r.replace('array_agg(articles_rel.external_id)', 'array_agg(articles_rel.external_id ORDER BY articles_rel.external_id COLLATE "C")')
            if kind == 'word_sentences_count':
                r += '\n  AND articles_rel.content IS NOT NULL'
                if guardian:
                    j = j.replace("data->'fields'->>'wordcount'", f"regexp_count({jc}, '\\S+')")
        # Normalize UUID outputs to text without changing filters or expressions.
        j = j.replace("(data->>'id')::uuid", "data->>'id'")
        relational[name] = r
        jsonb[name] = j
    for name in ('author_topic_rank', 'authors_no_rel', 'collaboration_distance'):
        sql = (ROOT/'relationalDatabase'/'queries'/f'{name}.sql').read_text()
        sql = re.sub(r'^\\set[^\n]*\n', '', sql, flags=re.M)
        sql = sql.replace(":'start_author'", "(ARRAY['Peter Ahrens', 'Peter Bradshaw'])[1 + :variant]")
        relational[name] = sql
    return relational, jsonb


if __name__ == '__main__':
    relational, jsonb = build()
    bundle(HERE/'pgbench.sql', relational)
    bundle(HERE/'jsonb_compare.sql', jsonb)
