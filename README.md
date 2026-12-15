# TeachTeam — Teaching Assistant Hiring Platform

[![CI](https://github.com/Wincerys/TeachTeam-web-based-platform/actions/workflows/ci.yml/badge.svg)](https://github.com/Wincerys/TeachTeam-web-based-platform/actions/workflows/ci.yml)

> ⚠️ **ACADEMIC INTEGRITY NOTICE**  
> This is a **university project** completed for **RMIT University - COSC2758: Full Stack Development**.  
> **DO NOT COPY OR REUSE THIS CODE FOR ACADEMIC SUBMISSIONS.**  
> This repository is public for **employment portfolio purposes only**.  
> Any academic use constitutes plagiarism and will be detected.

---

## 🎓 Project Information

**Course:** COSC2758 - Full Stack Development  
**Institution:** RMIT University  
**Semester:** Semester 1, 2025  
**Project Type:** Pair Assignment  
**Grade Received:** Distinction (DI)  
**Status:** ✅ Completed and Graded

---

## 👨‍💻 My Contributions (Jatanjeet Singh)

As a full-stack developer on this project, I contributed to both frontend and backend development:

### Backend Development
- Designed and implemented the REST API (Express) for sign-up, sign-in, applications and courses
- Wrote the data access layer with parameterised SQL queries (mysql2)
- Implemented JWT authentication middleware and bcrypt password hashing
- Validated input on both the client and the server
- Built the admin GraphQL API (Apollo Server) with queries and mutations for users, courses, lecturer assignments and reports
- Wrote the database setup script and seed data

### Frontend Development
- Built responsive React + TypeScript pages using functional components and hooks
- Implemented sign-up, sign-in and sign-out, with routes restricted by role
- Created the tutor and lab-assistant application form with validation (React Hook Form)
- Built the lecturer page for browsing applicants, searching by name, filtering by course and seeing counts by status
- Built the admin dashboard for blocking users, managing courses, assigning lecturers and viewing reports

### Database Design
- Created the Entity-Relationship Diagram (ERD) for the normalised schema
- Designed the users, courses, applications and course-assignment tables
- Added foreign keys, unique constraints and indexes
- Normalised the schema to avoid redundant data

### DevOps & Architecture
- Set up the multi-project architecture (frontend, REST backend, admin frontend, admin GraphQL backend)
- Configured the build processes and environment variables
- Structured the backends as routes → controllers → database
- Managed version control with Git and GitHub

---

## 📋 Project Overview

TeachTeam is a comprehensive web-based platform designed to streamline the hiring process for teaching assistants (tutors and lab assistants) at RMIT University. The system supports three user roles:

- **Candidates**: Apply for tutor and/or lab assistant positions across multiple courses
- **Lecturers**: Review applications, filter candidates, and select teaching assistants for their courses
- **Administrators**: Manage courses, assign lecturers, generate reports, and oversee the entire system

The platform provides an intuitive interface for candidates to showcase their skills and availability, while giving lecturers powerful filtering and visualization tools to make informed hiring decisions.

---

## ✨ Key Features

### For Candidates
- User registration and authentication with profile management
- Apply for tutor and/or lab assistant roles across multiple courses
- Track application status and history
- Manage availability and skill sets
- Upload and manage user experience information

### For Lecturers
- View applications for assigned courses only
- Advanced filtering by candidate name, session type, availability, and skills
- Visual representation of applicant statistics
- Select and manage teaching assistants for courses
- Export candidate lists and reports

### For Administrators (Separate Dashboard)
- Assign lecturers to courses for each semester
- Add, edit, and delete courses
- Block/unblock candidate accounts
- Generate comprehensive reports:
  - Candidates selected for each course
  - Candidates chosen for 3+ courses
  - Candidates not selected for any course

---

## 🛠️ Technology Stack

### Frontend (Main Application)
- **React 18** with **TypeScript**
- **Vite** for build tooling and development server
- **Tailwind CSS** for styling
- **Axios** for HTTP requests
- **React Router** for navigation
- **React Hook Form** for form handling and validation

### Frontend (Admin Dashboard)
- **React 18** with **TypeScript** and **Vite**
- **Apollo Client** for GraphQL queries and mutations
- **Tailwind CSS** for styling

### Backend (REST API)
- **Node.js** with **Express** and **TypeScript**
- **MySQL** via **mysql2** with parameterised SQL queries
- **JWT** for authentication
- **bcryptjs** for password hashing
- **Helmet** and **CORS** middleware

### Backend (Admin GraphQL API)
- **Node.js** with **Apollo Server 4** and **TypeScript**
- **MySQL** via **mysql2**
- **JWT**-protected admin queries and mutations

### Architecture
- **MVC-style structure**: routes → controllers → database
- Separate concerns: Frontend, REST API, GraphQL API, Database
- RESTful API design principles
- GraphQL for complex admin queries
- Normalized relational database schema

---

## 🏗️ System Architecture

![System Architecture](image.png)

---

## 🗄️ Database Schema

The application uses a normalized MySQL database. The full schema is in
[`database/01-schema.sql`](database/01-schema.sql):

- **users**: candidate (tutor), lecturer and admin accounts, including whether the account is blocked
- **courses**: available courses, and whether each is active
- **applications**: a candidate's application for one course, with their availability, role, experience and status (`pending`, `approved` or `rejected`)
- **course_assignments**: which lecturers teach which courses, per semester and year

**Note:** Full Entity-Relationship Diagram (ERD) is included in the backend project folder.

**Key Relationships:**
- One User can have many Applications (one-to-many); a user can apply only once per course
- One Course can have many Applications (one-to-many)
- Many Lecturers can be assigned to many Courses (many-to-many, through course_assignments)

---

## 🚀 Installation & Setup

### Prerequisites
- Node.js 20+ and npm
- Docker, for the local MySQL database (or your own MySQL 8 server)

### Quick Start

```bash
git clone https://github.com/Wincerys/TeachTeam-web-based-platform.git
cd TeachTeam-web-based-platform

# 1. Install all four projects
npm install

# 2. Create .env files from the examples (defaults match the Docker database)
cp backend/.env.example backend/.env
cp admin-dashboard/admin-backend/.env.example admin-dashboard/admin-backend/.env

# 3. Start MySQL, with the schema and example courses loaded
npm run db:up

# 4. Run everything (API, frontend, admin API, admin frontend)
npm run dev
```

On Windows, use `copy` instead of `cp`.

### Access Points

| Service | URL |
|---------|-----|
| Main application | http://localhost:3000 |
| REST API | http://localhost:5000/api (health check at `/health`) |
| Admin dashboard | http://localhost:5173 |
| Admin GraphQL API | http://localhost:4000/graphql |

Create tutor and lecturer accounts on the main application's sign-up page.
The admin dashboard signs in as `admin` / `admin`, an account fixed by the
assignment's requirements.

### Using Your Own MySQL Server

Create a database, run `database/01-schema.sql` and then `database/02-seed.sql` in it,
and put its connection details in both `.env` files.

### Project Layout

```
├── frontend/                  # Main React app (candidates and lecturers)
├── backend/                   # REST API (Express)
├── admin-dashboard/
│   ├── admin-frontend/        # Admin React app (Apollo Client)
│   └── admin-backend/         # Admin GraphQL API (Apollo Server)
├── database/                  # Schema and seed data
├── scripts/smoke-test.sh      # End-to-end API checks
├── docker-compose.yml         # Local MySQL
└── package.json               # install / build / dev scripts for all projects
```

---

## 🧪 Testing

```bash
npm run build                  # builds all four projects, type-checking each
```

`scripts/smoke-test.sh` runs end-to-end checks against both running APIs:
- sign-up and sign-in, including bad passwords and duplicate accounts
- applying for a course, including the one-application-per-course rule
- as admin: listing users and courses, creating a course, assigning a lecturer, and the reports
- blocking a tutor, who can then no longer sign in

On every push, GitHub Actions starts MySQL, loads the schema, builds all four
projects, starts both APIs and runs the smoke test.

---

## 🎨 Design Features

- **Responsive Navigation Bar** with intuitive sign-in/sign-up
- **Custom Branding** with clickable logo returning to home
- **Modal Sign-In Component** for quick authentication
- **Quick Apply Widget** for easy candidate applications
- **Real-time Alerts** for user feedback on actions
- **Consistent Layout** across all pages (header, main content, footer)
- **Visual Statistics** with color-coded applicant data
- **Status Indicators** ("Not Yet Selected", "Most Selected" badges)
- **Professional Styling** using Tailwind CSS
- **Accessibility Features** with proper ARIA labels

---

## 🎯 Technical Highlights

### Frontend Architecture
- Separation of presentation and business logic
- Reusable component library
- React context (`useUser`) for the signed-in user
- Type-safe API calls with TypeScript interfaces

### Backend Architecture
- Clean separation of concerns (Routes → Controllers → Database)
- Input validation at multiple layers
- Secure password hashing with bcrypt
- JWT-based stateless authentication
- Error handling middleware
- Parameterised SQL queries, which prevent SQL injection

### GraphQL Implementation
- Type-safe schema definition
- Efficient query resolution
- Admin-only access enforced in every resolver

---

## 📚 Learning Outcomes Achieved

Through this project, I developed expertise in:

✅ **Full-Stack Development**: End-to-end application development from database to UI  
✅ **TypeScript Proficiency**: Type-safe development across entire stack  
✅ **Database Design**: Normalized schema design and optimization  
✅ **API Development**: RESTful and GraphQL API implementation  
✅ **Authentication**: Secure user authentication with JWT  
✅ **React Best Practices**: Functional components, hooks, and state management  
✅ **GraphQL**: Schema design, queries, and mutations  
✅ **DevOps**: Multi-project architecture and environment management  
✅ **Code Quality**: Input validation, error handling, and type safety

---

## 🔧 Key Technical Decisions

### Why Separate Admin Dashboard?
- **Security**: Isolated admin functionality from public application
- **Scalability**: Independent deployment and scaling
- **Technology**: Opportunity to demonstrate GraphQL expertise
- **Performance**: Optimized queries for complex reporting needs

### Why GraphQL for Admin?
- **Efficient Queries**: Fetch exactly the data needed for reports
- **Type Safety**: A typed schema shared by the API and the dashboard
- **Flexibility**: Complex filtering and aggregations in single query

### Database Normalization
- Avoided data redundancy
- Ensured data integrity with proper constraints
- Optimized for read and write operations
- Scalable design for future growth

---

## 📧 Contact

**For Employers/Recruiters:**

This project demonstrates my proficiency in modern full-stack development using industry-standard technologies. I successfully implemented a complex multi-user system with separate REST and GraphQL APIs, normalized database design, and responsive React frontends. The project received a Distinction grade.

**Jatanjeet Singh**  
📧 Email: jsgk1056@gmail.com  
💼 LinkedIn: [linkedin.com/in/jatanjeet-singh](https://www.linkedin.com/in/jatanjeet-singh-317961332/)  
🐙 GitHub: [github.com/Wincerys](https://github.com/Wincerys)

---

## 📄 License

```
Copyright (c) 2025 Jatanjeet Singh
All Rights Reserved

ACADEMIC PROJECT - NOT FOR REUSE

This code is provided for portfolio demonstration purposes only.
NOT licensed for use, modification, or distribution.
Academic use constitutes plagiarism and academic dishonesty.
```

---

## 🙏 Acknowledgments

- **Technologies**: React, TypeScript, Node.js, Express, GraphQL, Apollo, MySQL
- **Styling**: Tailwind CSS
- **Build Tools**: Vite
- **Documentation**: RMIT University course materials
- **Icons & Assets**: Sourced from royalty-free resources

---

**Project Status:** ✅ Completed | 🎓 Graded (DI) | 🔒 Academic Portfolio Only

---


*This project was developed as part of RMIT University's Full Stack Development course, demonstrating proficiency in modern web application development using TypeScript, React, Node.js, and both REST and GraphQL APIs.*
