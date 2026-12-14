-- Example courses so the apply form has something to choose from.
-- Users are created through the sign-up page; the admin dashboard signs in
-- with its own fixed admin account (see README).
INSERT INTO courses (code, name, description, is_active) VALUES
  ('COSC1111', 'Introduction to Programming', 'Programming fundamentals in Python.', TRUE),
  ('COSC2222', 'Data Structures and Algorithms', 'Lists, trees, graphs and algorithm analysis.', TRUE),
  ('COSC3333', 'Web Development', 'Building full-stack web applications.', TRUE),
  ('COSC4444', 'Database Systems', 'Relational design, SQL and transactions.', TRUE),
  ('COSC5555', 'Software Engineering', 'Team projects, testing and delivery.', FALSE);
