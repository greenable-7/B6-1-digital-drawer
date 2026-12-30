-- 핵심 쿼리 15개. 날짜 기준일은 2026-12-22 로 고정해서 쓴다 (DB 전용 날짜 함수를 쓰지 않으므로 표준 SQL 범위)
PRAGMA foreign_keys = ON;

-- [기본 조회 1] 가장 비싼 책 5권 (ORDER BY, LIMIT)
SELECT id, title, price
FROM book
ORDER BY price DESC
LIMIT 5;

-- [기본 조회 2] 2026-07-01 이후 가입한 회원, 가입일 순 (WHERE, ORDER BY)
SELECT id, name, joined_at
FROM member
WHERE joined_at >= '2026-07-01'
ORDER BY joined_at;

-- [기본 조회 3] 제목에 '데이터'가 들어간 책 검색 (WHERE LIKE)
SELECT id, title, author
FROM book
WHERE title LIKE '%데이터%';

-- [기본 조회 4] 2026-12-01 이후 최근 대여 기록 3건 (WHERE, ORDER BY, LIMIT)
SELECT id, member_id, book_id, rented_at
FROM rental
WHERE rented_at >= '2026-12-01'
ORDER BY rented_at DESC
LIMIT 3;

-- [조인 1] 책 제목과 카테고리 이름을 한 번에 보기 (INNER JOIN: book 과 category)
SELECT b.title, c.name AS category
FROM book b
INNER JOIN category c ON b.category_id = c.id
ORDER BY b.id;

-- [조인 2] 대여 중(RENTED)인 책 목록: 회원, 책, 반납 예정일. 연체 처리(Q13) 전이라 기한이 지난 건도 포함 (INNER JOIN 3개 테이블)
SELECT m.name, b.title, r.due_at
FROM rental r
INNER JOIN member m ON r.member_id = m.id
INNER JOIN book b ON r.book_id = b.id
WHERE r.status = 'RENTED'
ORDER BY r.due_at;

-- [조인 3] 대여 기록이 한 번도 없는 회원 (LEFT JOIN 후 짝이 없는 행만 남기기)
SELECT m.id, m.name
FROM member m
LEFT JOIN rental r ON r.member_id = m.id
WHERE r.id IS NULL;

-- [조인 4] 책이 한 권도 없는 카테고리 (LEFT JOIN 후 짝이 없는 행만 남기기)
SELECT c.id, c.name
FROM category c
LEFT JOIN book b ON b.category_id = c.id
WHERE b.id IS NULL;

-- [집계 1] 회원별 대여 횟수, 많은 순 (COUNT, GROUP BY)
SELECT m.name, COUNT(*) AS rental_count
FROM member m
INNER JOIN rental r ON r.member_id = m.id
GROUP BY m.id
ORDER BY rental_count DESC, m.name;

-- [집계 2] 카테고리별 책 수, 평균 가격, 가격 합계 (COUNT, AVG, SUM, GROUP BY)
SELECT c.name, COUNT(*) AS book_count, AVG(b.price) AS avg_price, SUM(b.price) AS total_price
FROM category c
INNER JOIN book b ON b.category_id = c.id
GROUP BY c.id
ORDER BY book_count DESC, c.name;

-- [집계 3] 가장 많이 대여된 책 TOP 3 (COUNT, GROUP BY, 랭킹)
SELECT b.title, COUNT(*) AS rental_count
FROM book b
INNER JOIN rental r ON r.book_id = b.id
GROUP BY b.id
ORDER BY rental_count DESC, b.title
LIMIT 3;

-- [서브쿼리 1] 전체 평균 가격보다 비싼 책 (괄호 안 쿼리가 먼저 평균을 계산)
SELECT title, price
FROM book
WHERE price > (SELECT AVG(price) FROM book)
ORDER BY price DESC;

-- [수정] 반납일이 지났는데 아직 안 돌려준 대여를 OVERDUE(연체)로 변경 (UPDATE)
UPDATE rental
SET status = 'OVERDUE'
WHERE status = 'RENTED'
  AND returned_at IS NULL
  AND due_at < '2026-12-22';

-- [삭제] 2026-10-10 이전에 빌려서 반납까지 끝난 오래된 기록 삭제 (DELETE)
DELETE FROM rental
WHERE status = 'RETURNED'
  AND rented_at < '2026-10-10';

-- [인덱스] rental.member_id 에 인덱스 생성 (CREATE INDEX)
-- 적용 이유: 회원별 대여 기록 조회와 JOIN 에서 member_id 로 자주 찾고, SQLite 는 FK 컬럼에 인덱스를 자동으로 만들어 주지 않기 때문
CREATE INDEX idx_rental_member_id ON rental (member_id);
