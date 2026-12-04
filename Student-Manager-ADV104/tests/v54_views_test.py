"""Compare old and new summary semantics in SQLite (NOT a MySQL migration test)."""
from pathlib import Path
from itertools import product
import sqlite3, re
root = Path(__file__).resolve().parents[1]
db=sqlite3.connect(':memory:')
db.executescript('''
CREATE TABLE enrollments(id INTEGER PRIMARY KEY);
CREATE TABLE grades(id INTEGER PRIMARY KEY,enrollment_id INTEGER,score NUMERIC);
CREATE TABLE grade_periods(id INTEGER PRIMARY KEY,enrollment_id INTEGER,period TEXT,score NUMERIC,locked_at TEXT);
CREATE TABLE grade_records(id INTEGER PRIMARY KEY,enrollment_id INTEGER,period TEXT,score NUMERIC,locked_at TEXT,legacy_source_id INTEGER,draft_participation_score NUMERIC);
''')
# Absent, participation-only, complete draft, submitted. Include zero as a real score.
for en, (legacy,*states) in enumerate(product([False,True],*[range(4)]*3),1):
    db.execute('INSERT INTO enrollments VALUES(?)',(en,))
    if legacy:
        db.execute('INSERT INTO grades VALUES(?,?,?)',(en,en,82.25))
        db.execute('INSERT INTO grade_records(enrollment_id,period,score,legacy_source_id) VALUES(?,?,?,?)',(en,'legacy',82.25,en))
    for period,state,value in zip(['prelim','midterm','finals'],states,[0,87.75,95.25]):
        if state==1:
            db.execute('INSERT INTO grade_records(enrollment_id,period,draft_participation_score) VALUES(?,?,?)',(en,period,79))
        elif state>=2:
            lock='2026-12-01' if state==3 else None
            db.execute('INSERT INTO grade_periods(enrollment_id,period,score,locked_at) VALUES(?,?,?,?)',(en,period,value,lock))
            db.execute('INSERT INTO grade_records(enrollment_id,period,score,locked_at) VALUES(?,?,?,?)',(en,period,value,lock))
for name,source in [('grade_summary','upgrade_v4.sql'),('published_grade_summary','upgrade_v5.sql')]:
    old=re.search(r'CREATE OR REPLACE VIEW '+name+r' AS\s.*?;', (root/'database'/source).read_text(), re.S).group()
    new=re.search(r'CREATE OR REPLACE VIEW '+name+r' AS\s.*?;', (root/'database'/'upgrade_v54.sql').read_text(), re.S).group()
    db.execute(old.replace('CREATE OR REPLACE VIEW '+name,'CREATE VIEW old_'+name))
    db.execute(new.replace('CREATE OR REPLACE VIEW','CREATE VIEW'))
    before=db.execute('SELECT * FROM old_'+name+' ORDER BY enrollment_id').fetchall()
    after=db.execute('SELECT * FROM '+name+' ORDER BY enrollment_id').fetchall()
    assert before==after,(name,[(a,b) for a,b in zip(before,after) if a!=b])
    print(f'{name}: {len(before)} fixture enrollments matched')
print('256 view comparisons passed; not a MySQL execution test.')
