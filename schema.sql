-- 6-1 디지털 서랍장(도서 대여) 스키마: 부모(category, member) 먼저, 자식(book, rental) 나중에 만든다
-- [SQLite 전용] PRAGMA foreign_keys: 연결할 때마다 켜야 FK 검사가 동작한다
PRAGMA foreign_keys = ON;
DROP TABLE IF EXISTS rental;
DROP TABLE IF EXISTS book;
DROP TABLE IF EXISTS member;
DROP TABLE IF EXISTS category;
-- 카테고리(서랍 칸 이름): 이름 중복 불가
-- [SQLite 전용] INTEGER PRIMARY KEY 는 번호 자동 증가 (표준 SQL의 자동 증가 문법은 DB마다 다름)
CREATE TABLE category (
    id    INTEGER PRIMARY KEY,
    name  TEXT    NOT NULL UNIQUE
);
-- 회원: 이메일 중복 불가. 날짜는 'YYYY-MM-DD' 글자로 저장 (SQLite 에는 진짜 DATE 형식이 없음)
CREATE TABLE member (
    id         INTEGER PRIMARY KEY,
    name       TEXT    NOT NULL,
    email      TEXT    NOT NULL UNIQUE,
    joined_at  DATE    NOT NULL
);
-- 도서: category 1개에 book 여러 권 (1:N). category_id 가 category.id 를 가리킴
CREATE TABLE book (
    id           INTEGER PRIMARY KEY,
    title        TEXT    NOT NULL,
    author       TEXT    NOT NULL,
    price        INTEGER NOT NULL CHECK (price >= 0),
    category_id  INTEGER NOT NULL,
    FOREIGN KEY (category_id) REFERENCES category (id)
);
-- 대여 기록: member 1명이 rental 여러 건 (1:N), book 1권도 rental 여러 건 (1:N). returned_at 이 비어 있으면 아직 반납 전
CREATE TABLE rental (
    id           INTEGER PRIMARY KEY,
    member_id    INTEGER NOT NULL,
    book_id      INTEGER NOT NULL,
    rented_at    DATE    NOT NULL,
    due_at       DATE    NOT NULL,
    returned_at  DATE,
    status       TEXT    NOT NULL CHECK (status IN ('RENTED', 'RETURNED', 'OVERDUE')),
    FOREIGN KEY (member_id) REFERENCES member (id),
    FOREIGN KEY (book_id)   REFERENCES book (id)
);
