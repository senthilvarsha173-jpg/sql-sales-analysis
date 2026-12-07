import sqlite3, re

con = sqlite3.connect("sales.db")
con.executescript(open("schema.sql").read())
con.executescript(open("data.sql").read())

sql = open("queries.sql").read()
blocks = re.split(r"\n(?=-{20,}\n-- Q\d+)", sql)

for b in blocks:
    title = re.search(r"-- (Q\d+\..*)", b)
    if not title:
        continue
    query = "\n".join(l for l in b.splitlines() if not l.strip().startswith("--")).strip().rstrip(";")
    cur = con.execute(query)
    print("\n" + title.group(1))
    print([c[0] for c in cur.description])
    for row in cur.fetchall()[:8]:
        print("  ", row)
