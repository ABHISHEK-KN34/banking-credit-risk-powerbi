# Python 3.12, pip install xlrd duckdb
from pathlib import Path
import hashlib,xlrd,duckdb,zipfile,os
os.chdir(Path(__file__).resolve().parent)
assert hashlib.sha256(Path("source.zip").read_bytes()).hexdigest()=="56c885f84457f6680f8438f02bfcdac9579323d8a94465ee5f26e32baa727602"
z=zipfile.ZipFile("source.zip")
s=xlrd.open_workbook(file_contents=z.read(z.namelist()[0])).sheet_by_index(0)
db=duckdb.connect()
q=db.execute
q('create table raw ('+', '.join('"'+n+'" bigint' for n in s.row_values(1))+')')
import tempfile
import csv,io
buf=io.StringIO()
w=csv.writer(buf)
for i in range(2,s.nrows):
 r=s.row_values(i)
 assert all(isinstance(x,float) and x.is_integer() for x in r)
 w.writerow(map(int,r))
buf.seek(0)
with tempfile.TemporaryDirectory(dir='.') as tmp:
 f=Path(tmp)/'raw.csv'
 f.write_bytes(buf.getvalue().encode())
 q(f"copy raw from '{f}' (header false)")
assert q('select count(*),count(distinct id),min(limit_bal)>0,bool_and("default payment next month" in (0,1)),min(pay_0),max(pay_0) from raw').fetchone()==(30000,30000,True,True,-2,8)
q(Path('transform.sql').read_text())
assert q('select count(*) from Clients join Status using(StatusKey) join Limits using(BandKey)').fetchone()[0]==30000
for t in ['Clients','Status','Limits']:q(f"copy {t} to '{t}.csv' (header)")
for line in Path('checks.sql').read_text().strip().split(';'):
 if line.strip():print(q(line).fetchall())

q(Path("audit.sql").read_text())
assert q("select count(*),bool_and(matched) from audit").fetchone()==(30,True)
print("All 30 raw vs export comparisons passed. Blank keys denote subtotals.")
