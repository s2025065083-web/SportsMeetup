-- Sports Meetup Relational Schema & Seed Data
-- Maps Firestore collections: login_activity, venues, reservations, psb_requests, users, queries, complaints

CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(32) PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL UNIQUE,
  role VARCHAR(20) NOT NULL CHECK (role IN ('Admin', 'Manager', 'User'))
);

CREATE TABLE IF NOT EXISTS venues (
  id VARCHAR(32) PRIMARY KEY,
  name VARCHAR(140) NOT NULL,
  sport VARCHAR(60) NOT NULL,
  location VARCHAR(120) NOT NULL,
  rate_pkr_hr INT NOT NULL CHECK (rate_pkr_hr IN (300, 450, 500)),
  status VARCHAR(30) NOT NULL DEFAULT 'Approved'
);

CREATE TABLE IF NOT EXISTS reservations (
  id VARCHAR(32) PRIMARY KEY,
  venue_id VARCHAR(32) NOT NULL REFERENCES venues(id),
  booked_by VARCHAR(120) NOT NULL,
  booking_date DATE NOT NULL,
  time_slot VARCHAR(40) NOT NULL,
  rate_pkr_hr INT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Confirmed',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS login_activity (
  id SERIAL PRIMARY KEY,
  role VARCHAR(20) NOT NULL,
  username VARCHAR(120),
  logged_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS psb_requests (
  id SERIAL PRIMARY KEY,
  title VARCHAR(160) NOT NULL,
  note TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS queries (
  id VARCHAR(32) PRIMARY KEY,
  sender_name VARCHAR(120) NOT NULL,
  message TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Open'
);

CREATE TABLE IF NOT EXISTS complaints (
  id VARCHAR(32) PRIMARY KEY,
  sender_name VARCHAR(120) NOT NULL,
  issue TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'Investigating'
);

INSERT INTO users (id, name, email, role) VALUES
  ('u1', 'Hamza Tariq', 'hamza@sportsmeetup.pk', 'Admin'),
  ('u2', 'Ayesha Malik', 'ayesha@sportsmeetup.pk', 'Manager'),
  ('u3', 'Usman Khan', 'usman@sportsmeetup.pk', 'User');

INSERT INTO venues (id, name, sport, location, rate_pkr_hr, status) VALUES
  ('v1', 'Redline Futsal Arena', 'Futsal', 'Gulberg', 450, 'Approved'),
  ('v2', 'Cantt Badminton Hall', 'Badminton', 'Cantt', 300, 'Approved'),
  ('v3', 'Model Town Cricket Nets', 'Cricket', 'Model Town', 500, 'Approved'),
  ('v4', 'DHA Padel Court', 'Padel', 'DHA Phase 5', 500, 'Under Review'),
  ('v5', 'Johar Table Tennis Club', 'Table Tennis', 'Johar Town', 300, 'Approved'),
  ('v6', 'Liberty Hoops Court', 'Basketball', 'Liberty', 450, 'Flagged');

INSERT INTO reservations (id, venue_id, booked_by, booking_date, time_slot, rate_pkr_hr, status) VALUES
  ('r1', 'v1', 'Ali Raza', '2026-12-29', '06:00 PM - 07:00 PM', 450, 'Confirmed');

INSERT INTO queries (id, sender_name, message, status) VALUES
  ('q1', 'Bilal Ahmed', 'Can we book back-to-back futsal slots?', 'Open'),
  ('q2', 'Sana Noor', 'Do you offer group discounts on badminton?', 'Resolved');

INSERT INTO complaints (id, sender_name, issue, status) VALUES
  ('c1', 'Zainab Ali', 'Lighting at court 2 flickered during play.', 'Investigating'),
  ('c2', 'Omar Farooq', 'Gate opened 10 minutes late.', 'Resolved');
