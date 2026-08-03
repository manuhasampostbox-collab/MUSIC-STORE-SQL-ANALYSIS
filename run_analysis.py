import sqlite3, re

conn = sqlite3.connect("music_store.db")
cur = conn.cursor()

sql = open("analysis.sql").read()
# split on our own "-- Qn." comment markers
blocks = re.split(r"(?=-- Q\d+\.)", sql)
blocks = [b for b in blocks if b.strip()]

out = []
for b in blocks:
    header = b.strip().split("\n")[0]
    query = "\n".join(line for line in b.split("\n") if not line.strip().startswith("--"))
    query = query.strip().rstrip(";")
    if not query:
        continue
    out.append(f"\n{'='*70}\n{header}\n{'='*70}")
    try:
        cur.execute(query)
        rows = cur.fetchall()
        cols = [d[0] for d in cur.description]
        out.append(" | ".join(cols))
        for r in rows[:10]:
            out.append(" | ".join(str(x) for x in r))
        out.append(f"(showing up to 10 of {len(rows)} rows)")
    except Exception as e:
        out.append(f"ERROR: {e}")

result = "\n".join(out)
print(result)
with open("query_results.txt", "w") as f:
    f.write(result)

conn.close()
