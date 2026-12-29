# 6-1 정보를 깔끔하게 정리하는 디지털 서랍장 만들기

도서 대여 서비스를 주제로 테이블 설계 → 샘플 데이터 입력 → SQL 쿼리 15개 실행까지 해 본 SQLite 실습입니다. (백엔드 프레임워크 없음)

## 1. 주제와 테이블 구조
`category`(서랍 칸 이름), `member`(회원), `book`(책), `rental`(대여 기록) 4개 테이블입니다.
```
category 1 ──── N book 1 ──── N rental N ──── 1 member
```
| 관계 | 의미 |
|---|---|
| book.category_id → category.id | 카테고리 1개에 책 여러 권 |
| rental.book_id → book.id | 책 1권이 여러 번 대여될 수 있음 |
| rental.member_id → member.id | 회원 1명이 여러 번 대여할 수 있음 |

## 2. 폴더 구조
```
B6-1/
├── README.md        이 파일
├── schema.sql       테이블 생성 (PK/FK/제약조건)
├── data.sql         샘플 데이터 INSERT (테이블당 10행 이상)
├── queries.sql      핵심 쿼리 15개
├── fk_test.sql      FK/UNIQUE 가 실제로 막는지 확인하는 3문장
├── run_db.py        DB 만들기 + SQL 실행 + 결과 저장 도우미
├── results/         실행 결과 텍스트 (queries/info/check1~3)
└── docs/            01~05 설명 문서
```

## 3. 실행 방법 (Python 3.10 이상, 따로 설치할 것 없음)
```
python run_db.py info        # 테이블·행 수·PK·FK 확인
python run_db.py             # 쿼리 15개 실행 (results/queries_result.txt 저장)
python run_db.py check 1     # FK 차단 확인 (2, 3 도 같은 방식)
```
실행할 때마다 `digital_drawer.db` 를 지우고 새로 만들기 때문에 데이터가 꼬이지 않습니다.

## 4. 구현한 것 / 하지 않은 것
- 구현: 4개 테이블, PK, FK 3개, NOT NULL, UNIQUE, CHECK, 테이블당 10행 이상, 쿼리 15개(기본 4·조인 4·집계 3·서브쿼리 1·수정/삭제 2·인덱스 1), 결과 텍스트 저장, FK/UNIQUE 차단 확인
- 보너스: 2번(정합성 깨뜨려 보기)의 "에러 확인" 부분만 수행. 1번(JOIN vs 서브쿼리 비교), 3번(미니 리포트)은 하지 않음
- ERD(테이블 관계 그림): docs/images/tables.png
- 하지 않음: 스크린샷(텍스트 결과로 대체), 뷰·프로시저·트리거

## 5. DB 전용 문법
- `PRAGMA foreign_keys = ON` 과 `INTEGER PRIMARY KEY` 자동 번호는 SQLite 전용입니다. 해당 위치에 주석으로 표시했습니다.
- 날짜 함수는 쓰지 않고 `'2026-12-22'` 같은 글자로 비교해서 표준 SQL 범위에 맞췄습니다.
