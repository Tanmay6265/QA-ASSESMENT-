-- Algohire QA assessment - PostgreSQL
-- Run this complete script in dbfiddle.uk (PostgreSQL).
-- Dataset and "now" date are supplied by the assessment: 2026-03-01.
-- Each query has a one-line explanation.

DROP TABLE IF EXISTS messages, payments, bookings, guests, rooms CASCADE;
CREATE TABLE rooms (id INT PRIMARY KEY, room_number TEXT, room_type TEXT, beds INT, price_per_night INT, accessible BOOLEAN);
CREATE TABLE guests (id INT PRIMARY KEY, firstname TEXT, lastname TEXT, email TEXT, phone TEXT, created_at DATE);
CREATE TABLE bookings (id INT PRIMARY KEY, room_id INT, guest_id INT, checkin DATE, checkout DATE, totalprice INT, depositpaid BOOLEAN, status TEXT, created_at TIMESTAMP);
CREATE TABLE payments (id INT PRIMARY KEY, booking_id INT, amount INT, kind TEXT, status TEXT, paid_at TIMESTAMP);
CREATE TABLE messages (id INT PRIMARY KEY, guest_id INT, subject TEXT, created_at TIMESTAMP, is_read BOOLEAN);

INSERT INTO rooms VALUES
(1,'101','Single',1,2500,FALSE),(2,'102','Double',2,4000,TRUE),(3,'103','Twin',2,3800,FALSE),
(4,'201','Family',4,6500,TRUE),(5,'202','Suite',2,NULL,FALSE),(6,'101','Double',2,4000,FALSE),(7,'203','Single',1,0,FALSE);
INSERT INTO guests VALUES
(1,'Rahul','Verma','rahul.verma@example.com','9800000001','2026-01-04'),
(2,'Meera','Nair','meera.nair@example.com','9800000002','2026-01-09'),
(3,'Arjun','Mehta','arjun.mehta@example.com',NULL,'2026-01-15'),
(4,'Rahul','Verma','Rahul.Verma@example.com','9800000001','2026-01-20'),
(5,'Fatima','Khan','fatima.khanexample.com','9800000005','2026-02-01'),
(6,'Daniel','Joseph','daniel.joseph@example.com','9800000006','2026-02-11'),
(7,'Priya','Iyer','priya.iyer@example.com','9800000007','2026-02-14'),
(8,'Sameer','Ali','sameer.ali@example.com','9800000008','2026-02-25');
INSERT INTO bookings VALUES
(1,1,1,'2026-03-10','2026-03-14',10000,TRUE,'confirmed','2026-02-01 10:00'),
(2,1,2,'2026-03-12','2026-03-15',7500,TRUE,'confirmed','2026-02-03 11:30'),
(3,2,3,'2026-03-05','2026-03-03',8000,FALSE,'confirmed','2026-02-04 09:15'),
(4,3,4,'2026-03-20','2026-03-20',3800,FALSE,'confirmed','2026-02-06 16:00'),
(5,4,6,'2026-02-10','2026-02-13',19500,TRUE,'confirmed','2026-02-20 12:00'),
(6,9,7,'2026-03-08','2026-03-09',2500,TRUE,'confirmed','2026-02-15 08:45'),
(7,2,42,'2026-03-18','2026-03-21',12000,TRUE,'confirmed','2026-02-16 14:20'),
(8,4,2,'2026-03-25','2026-03-28',21000,TRUE,'Confirmed','2026-02-18 19:05'),
(9,3,8,'2026-03-12','2026-03-14',7600,TRUE,'cancelled','2026-02-22 07:40'),
(10,2,1,'2026-04-02','2026-04-04',8000,FALSE,'confirmed','2026-02-26 21:10'),
(11,6,6,'2026-03-12','2026-03-13',4000,TRUE,'confirmed','2026-02-27 10:00');
INSERT INTO payments VALUES
(1,1,10000,'charge','captured','2026-02-01 10:02'),(2,2,7500,'charge','captured','2026-02-03 11:31'),
(3,2,7500,'charge','captured','2026-02-03 11:31'),(4,5,19500,'charge','captured','2026-02-20 12:01'),
(5,8,25000,'charge','captured','2026-02-18 19:06'),(6,9,7600,'charge','captured','2026-02-22 07:41'),
(7,15,4000,'charge','captured','2026-02-24 13:00'),(8,11,4000,'charge','failed','2026-02-27 10:01'),
(9,6,2500,'charge','captured','2026-02-15 08:40');
INSERT INTO messages VALUES
(1,2,'Late check-in','2026-02-03 12:00',TRUE),(2,1,'Parking','2026-02-02 09:00',FALSE),
(3,99,'Refund request','2026-02-23 18:30',FALSE),(4,8,'Cancellation','2026-02-22 07:45',TRUE);

-- Q1. Every room, including rooms with zero confirmed bookings, with booking count and booked value.
SELECT r.id, r.room_number, r.room_type,
       COUNT(b.id) FILTER (WHERE LOWER(b.status) = 'confirmed') AS confirmed_booking_count,
       COALESCE(SUM(b.totalprice) FILTER (WHERE LOWER(b.status) = 'confirmed'), 0) AS total_booked_value
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;

-- Q2. Guests with more than one booking, using GROUP BY and HAVING.
SELECT g.id, g.firstname, g.lastname, COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, g.firstname, g.lastname
HAVING COUNT(b.id) > 1
ORDER BY g.id;

-- Q3. Rooms free for every night from Mar 12 through the night of Mar 13,
-- checking out on Mar 14 frees the room that day. Half-open overlap rule:
-- existing.checkin < requested_checkout AND existing.checkout > requested_checkin.
SELECT r.id, r.room_number, r.room_type
FROM rooms r
WHERE NOT EXISTS (
  SELECT 1 FROM bookings b
  WHERE b.room_id = r.id
    AND LOWER(b.status) = 'confirmed'
    AND b.checkin < DATE '2026-03-14'
    AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;

-- Q4. Number of booked nights per room in March 2026; clip each booking to March.
-- Cancelled bookings are excluded; malformed/zero-length date ranges contribute zero.
SELECT r.id, r.room_number,
       COALESCE(SUM(
         GREATEST(0,
           LEAST(b.checkout, DATE '2026-04-01') -
           GREATEST(b.checkin, DATE '2026-03-01')
         )
       ) FILTER (WHERE LOWER(b.status) = 'confirmed'), 0) AS march_nights
FROM rooms r
LEFT JOIN bookings b ON b.room_id = r.id
GROUP BY r.id, r.room_number
ORDER BY r.id;

-- DATA AUDIT A: bookings with missing room references.
SELECT b.id AS booking_id, b.room_id FROM bookings b
LEFT JOIN rooms r ON r.id=b.room_id WHERE r.id IS NULL;

-- DATA AUDIT B: bookings with missing guest references.
SELECT b.id AS booking_id, b.guest_id FROM bookings b
LEFT JOIN guests g ON g.id=b.guest_id WHERE g.id IS NULL;

-- DATA AUDIT C: invalid date ranges (checkout must be after checkin).
SELECT id, checkin, checkout FROM bookings WHERE checkout <= checkin;

-- DATA AUDIT D: duplicate room numbers (if room_number is intended to be unique).
SELECT room_number, COUNT(*) AS occurrences FROM rooms
GROUP BY room_number HAVING COUNT(*) > 1;

-- DATA AUDIT E: room prices that are NULL or non-positive.
SELECT id, room_number, price_per_night FROM rooms
WHERE price_per_night IS NULL OR price_per_night <= 0;

-- DATA AUDIT F: malformed email heuristic (not a complete RFC email validator).
SELECT id, email FROM guests
WHERE email IS NULL OR email !~* '^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}$';

-- DATA AUDIT G: duplicate guest email ignoring case.
SELECT LOWER(email) AS normalized_email, COUNT(*) AS occurrences,
       ARRAY_AGG(id ORDER BY id) AS guest_ids
FROM guests WHERE email IS NOT NULL
GROUP BY LOWER(email) HAVING COUNT(*) > 1;

-- DATA AUDIT H: captured payments whose booking ID does not exist.
SELECT p.id AS payment_id, p.booking_id FROM payments p
LEFT JOIN bookings b ON b.id=p.booking_id WHERE b.id IS NULL;

-- DATA AUDIT I: multiple captured charge payments for same booking (possible duplicate charge).
SELECT booking_id, COUNT(*) AS captured_charge_count, SUM(amount) AS captured_amount
FROM payments WHERE status='captured' AND kind='charge'
GROUP BY booking_id HAVING COUNT(*) > 1;

-- DATA AUDIT J: payment amount differs from booking total for captured charges.
SELECT p.id AS payment_id, p.booking_id, p.amount, b.totalprice
FROM payments p JOIN bookings b ON b.id=p.booking_id
WHERE p.status='captured' AND p.kind='charge' AND p.amount <> b.totalprice;

-- DATA AUDIT K: messages with missing guest references.
SELECT m.id AS message_id, m.guest_id FROM messages m
LEFT JOIN guests g ON g.id=m.guest_id WHERE g.id IS NULL;

-- DATA AUDIT L: inconsistent status casing / unsupported status values.
SELECT id, status FROM bookings
WHERE status NOT IN ('confirmed','cancelled','pending');

-- DATA AUDIT M: confirmed overlapping bookings for the same room.
SELECT b1.id AS booking_1, b2.id AS booking_2, b1.room_id
FROM bookings b1
JOIN bookings b2 ON b1.room_id=b2.room_id AND b1.id < b2.id
WHERE LOWER(b1.status)='confirmed' AND LOWER(b2.status)='confirmed'
  AND b1.checkin < b2.checkout AND b1.checkout > b2.checkin;

-- DATA AUDIT N: bookings with non-positive total price.
SELECT id, totalprice FROM bookings WHERE totalprice <= 0;

-- DATA AUDIT O: guest phone numbers missing (business rule must be confirmed).
SELECT id, firstname, lastname FROM guests WHERE phone IS NULL OR BTRIM(phone)='';

-- CONSTRAINT RECOMMENDATIONS (review business rules before applying):
-- ALTER TABLE bookings ADD CONSTRAINT chk_booking_dates CHECK (checkout > checkin);
-- ALTER TABLE rooms ADD CONSTRAINT chk_room_price CHECK (price_per_night > 0);
-- ALTER TABLE bookings ADD CONSTRAINT fk_booking_room FOREIGN KEY (room_id) REFERENCES rooms(id);
-- ALTER TABLE bookings ADD CONSTRAINT fk_booking_guest FOREIGN KEY (guest_id) REFERENCES guests(id);
-- ALTER TABLE payments ADD CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES bookings(id);
-- ALTER TABLE messages ADD CONSTRAINT fk_message_guest FOREIGN KEY (guest_id) REFERENCES guests(id);
-- CREATE UNIQUE INDEX uq_rooms_room_number ON rooms(room_number); -- only if room numbers must be unique.
-- CREATE UNIQUE INDEX uq_guests_email_ci ON guests(LOWER(email)); -- only if one account per email is required.
-- Preventing overlapping stays needs an exclusion constraint using daterange and btree_gist,
-- or a transactional availability check; a simple CHECK constraint cannot inspect other rows.
-- Payment idempotency should use a unique provider transaction/idempotency key, not amount alone.
