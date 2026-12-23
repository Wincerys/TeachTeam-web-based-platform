-- Example courses so the apply form has something to choose from.
-- Users are created through the sign-up page; the admin dashboard signs in
-- with its own fixed admin account (see README).
INSERT INTO courses (code, name, description, is_active) VALUES
  ('CS101', 'Introduction to Programming', 'Programming fundamentals in Python.', TRUE),
  ('CS201', 'Data Structures and Algorithms', 'Lists, trees, graphs and algorithm analysis.', TRUE),
  ('CS301', 'Web Development', 'Building full-stack web applications.', TRUE),
  ('CS302', 'Database Systems', 'Relational design, SQL and transactions.', TRUE),
  ('CS401', 'Software Engineering', 'Team projects, testing and delivery.', FALSE);
