-- 규칙이 실제로 막는지 확인하는 파일. 아래 3개는 모두 에러가 나는 것이 정상이다
PRAGMA foreign_keys = ON;
-- 없는 회원(999번)으로 대여 기록 넣기 → FK 가 막아야 함
INSERT INTO rental (id, member_id, book_id, rented_at, due_at, returned_at, status) VALUES (99, 999, 1, '2026-12-22', '2027-01-05', NULL, 'RENTED');
-- 대여 기록이 남아 있는 회원(1번) 삭제하기 → FK 가 막아야 함
DELETE FROM member WHERE id = 1;
-- 이미 있는 이메일로 회원 추가하기 → UNIQUE 가 막아야 함
INSERT INTO member (id, name, email, joined_at) VALUES (99, '중복회원', 'haneul@example.com', '2026-12-22');
