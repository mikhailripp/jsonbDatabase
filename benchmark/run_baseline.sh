#!/bin/sh
# Run inside the PostgreSQL container with the bundled pgbench.sql
set -eu
export LC_ALL=C

fail() { printf '%s\n' "$*" >&2; exit 1; }
[ "$#" -eq 2 ] || fail 'Usage: run_baseline.sh PGBENCH_SQL --smoke|OUTPUT_DIR'
sql=$1
output=$2
[ -r "$sql" ] || fail "Cannot read $sql"

# Read the dispatcher in order and derive variant counts from its arrays.
cases=$(awk '
    /^-- case [0-9]+: [a-z0-9_]+$/ {
        if (id) print id, name, variants
        id=$3; sub(/:$/, "", id); name=$4; variants=1; next
    }
    id && /\[1 \+ :variant\]/ {
        if (!match($0, /ARRAY\[[^]]+\]/)) exit 1
        n=split(substr($0, RSTART, RLENGTH), a, /\047, \047/)
        if (variants != 1 && variants != n) exit 1
        variants=n
    }
    END { if (id) print id, name, variants }
' "$sql") || fail 'Cannot parse benchmark cases'
[ -n "$cases" ] || fail 'No benchmark cases found'

measure() {
    result=$(pgbench -U "${PGUSER:-postgres}" -n -c 1 -j 1 -M simple -t 1 \
        -D "case=$case_id" -D "variant=$variant" -f "$sql" \
        "${PGDATABASE:-documentdb}" 2>&1) || fail "$name v$variant: $result"
    metrics=$(printf '%s\n' "$result" | awk '
        /^number of transactions actually processed:/ { split($NF,a,"/"); tx=a[1] }
        /^number of failed transactions:/ { failed=$5 }
        /^latency average = / { latency=$4 }
        /^tps = / { tps=$3 }
        END {
            if (tx != "1" || failed != "0" || latency !~ /^[0-9]+[.][0-9]+$/ || tps !~ /^[0-9]+[.][0-9]+$/) exit 1
            print tx "," failed "," latency "," tps
        }
    ') || fail "$name v$variant: unexpected pgbench result: $result"
}

header='query,variant,run,transactions,failed,avg_latency_ms,tps'
if [ "$output" != --smoke ]; then
    mkdir -p -- "$output"
    csv=$output/metrics.csv
    if [ -e "$csv" ]; then
        awk -F, -v header="$header" 'NR==1 {if ($0!=header) exit 1; next}
             NF!=7 || $4!=1 || $5!=0 || seen[$1 FS $2 FS $3]++ {exit 1}
             END {if (!NR) exit 1}' "$csv" || fail "Invalid existing metrics: $csv"
    else
        printf '%s\n' "$header" > "$csv"
    fi
fi

count=0
while read -r case_id name variants; do
    variant=0
    while [ "$variant" -lt "$variants" ]; do
        measure  # warm-up.
        if [ "$output" != --smoke ]; then
            for run in 1 2 3; do
                if awk -F, -v q="$name" -v v="$variant" -v r="$run" \
                    '$1==q && $2==v && $3==r {found=1} END {exit !found}' "$csv"; then
                    continue
                fi
                measure
                printf '%s\n' "$result" > "$output/$name.v$variant.r$run.log"
                printf '%s,%s,%s,%s\n' "$name" "$variant" "$run" "$metrics" >> "$csv"
            done
        fi
        count=$((count + 1))
        variant=$((variant + 1))
    done
    printf '%s: %s variant(s) OK\n' "$name" "$variants" >&2
done <<EOF
$cases
EOF
printf '%s cases verified\n' "$count" >&2
