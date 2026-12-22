import sqlite3
import sys
import unicodedata
from functools import wraps
from pathlib import Path

BASE_DIR = Path(__file__).parent
DB_PATH  = BASE_DIR / "digital_drawer.db"
OUT_DIR  = BASE_DIR / "results"
STATE    = {"log": None}

# 화면에 출력하고, 결과 파일이 정해져 있으면 한 줄씩 덧붙여 저장
def emit(text=""):
    print(text)
    if STATE["log"]:
        with open(STATE["log"], "a", encoding="utf-8") as f:
            f.write(text + "\n")

# 에러 처리를 이 데코레이터 한 곳에 모은다 (본문에는 try/except 없음)
def handle_errors(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        try:
            return func(*args, **kwargs)
        except (sqlite3.Error, OSError, ValueError, IndexError) as e:
            emit(f"[에러] {type(e).__name__}: {e}")
            return 1
    return wrapper

# 한글은 2칸, 영문·숫자는 1칸으로 계산한 글자 폭
def display_width(text):
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in text)

# 열 이름과 행들을 세로선(|)으로 맞춘 표 글자로 변환
def format_table(columns, rows):
    cells  = [["NULL" if v is None else str(v) for v in row] for row in rows]
    widths = [max(display_width(x) for x in col) for col in zip(columns, *cells)]
    line   = lambda row: " | ".join(x + " " * (w - display_width(x)) for x, w in zip(row, widths))
    return "\n".join([line(columns), "-+-".join("-" * w for w in widths)] + [line(r) for r in cells])

# sql 파일을 (설명 주석, SQL 문장) 목록으로 나눔. PRAGMA 줄은 건너뜀
def parse_sql(name):
    items, notes, buf = [], [], ""
    for line in (BASE_DIR / name).read_text(encoding="utf-8").splitlines():
        if not buf and line.startswith("--"):
            notes.append(line[2:].strip())
        elif buf or line.strip():
            buf += line + "\n"
            if sqlite3.complete_statement(buf):
                if not buf.upper().startswith("PRAGMA"):
                    items.append((" / ".join(notes), buf.strip()))
                notes, buf = [], ""
    return items

# schema.sql → data.sql 순서로 실행해 새 DB 를 만든다
def build_db(conn):
    for name in ("schema.sql", "data.sql"):
        conn.executescript((BASE_DIR / name).read_text(encoding="utf-8"))

# 문장 1개를 실행하고 설명, SQL, 결과(표 또는 변경 행 수)를 출력
def run_statement(conn, label, note, sql):
    emit(f"### {label}. {note}")
    emit(sql)
    cur = conn.execute(sql)
    if cur.description:
        rows = cur.fetchall()
        emit(format_table([d[0] for d in cur.description], rows))
        emit(f"=> {len(rows)}행")
    else:
        emit(f"=> 실행 완료 (변경된 행 수: {max(cur.rowcount, 0)})")
    emit()

# 테이블별 행 수, PK 컬럼, FK 연결을 보여줌
def show_info(conn):
    names = [r[0] for r in conn.execute("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' ORDER BY rowid")]
    for name in names:
        count = conn.execute(f"SELECT COUNT(*) FROM {name}").fetchone()[0]
        pks   = [r[1] for r in conn.execute(f"PRAGMA table_info({name})") if r[5]]
        fks   = [f"{r[3]} -> {r[2]}.{r[4]}" for r in conn.execute(f"PRAGMA foreign_key_list({name})")]
        emit(f"{name:<9} 행 수: {count:>2} | PK: {', '.join(pks)} | FK: {', '.join(fks) or '없음'}")

# 사용법: python run_db.py [queries | info | check 번호]
@handle_errors
def main():
    args = sys.argv[1:]
    mode = args[0] if args else "queries"
    OUT_DIR.mkdir(exist_ok=True)
    DB_PATH.unlink(missing_ok=True)
    conn = sqlite3.connect(DB_PATH)
    build_db(conn)
    if mode == "check":
        no, items, prefix = int(args[1]), parse_sql("fk_test.sql"), f"check{args[1]}"
    elif mode == "info":
        no, items, prefix = 0, [], "info"
    else:
        no, items, prefix = 0, parse_sql("queries.sql"), "queries"
    STATE["log"] = OUT_DIR / f"{prefix}_result.txt"
    STATE["log"].unlink(missing_ok=True)
    emit(f"SQLite {sqlite3.sqlite_version} | foreign_keys = {conn.execute('PRAGMA foreign_keys').fetchone()[0]} (1 이면 켜짐)")
    emit()
    if mode == "info":
        show_info(conn)
    elif mode == "check":
        if not 1 <= no <= len(items):
            raise ValueError(f"check 번호는 1~{len(items)} 사이여야 합니다")
        run_statement(conn, f"확인 {no}", *items[no - 1])
    else:
        for i, (note, sql) in enumerate(items, 1):
            run_statement(conn, f"Q{i:02d}", note, sql)
    conn.close()
    return 0

if __name__ == "__main__":
    sys.exit(main())
