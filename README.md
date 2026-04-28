# QuizMaster (Full-Stack Quiz App)

QuizMaster is a full-stack quiz application with:

- A **Flutter** frontend (**mobile**) for players and admins
- A **Node.js (Express)** backend API
- A **MongoDB** database for users, quizzes, and categories

The app focuses on a clean learning flow: users register/login, pick a category, take a timed quiz, and view results and a leaderboard. Admins get a dashboard to manage users, quizzes/questions, and categories.

## Repo Structure

- `frontend/` Flutter app (UI + state management + API client)
- `backend/` Express REST API (auth, quizzes, categories, users)
- `brain/` local scratch/notes used during development

## Key Features

### Player Experience (Flutter Mobile)

- Welcome screen, registration, and login
- Category browsing (fetched from the backend)
- Timed quiz experience with multi-choice questions
- Results screen (score + points)
- Profile screen (username/email/score/level/role)
- Leaderboard screen (top players by score)

### Admin Experience (Flutter Mobile)

- Admin dashboard route: `/admin`
- User management (list/update/delete)
- Quiz/question management (create/update/delete quizzes)
- Category management (create/update/delete + reorder)

## Technology Used

### Frontend (`frontend/`) (Mobile App)

- Flutter / Dart
- `provider` for state management
- `http` for API requests
- `shared_preferences` for storing JWT token locally
- `google_fonts` for typography

Entry point: `frontend/lib/main.dart`

API client: `frontend/lib/services/api_service.dart`

### Backend (`backend/`)

- Node.js
- Express (REST API)
- Mongoose (MongoDB ODM)
- JWT authentication (`jsonwebtoken`)
- Password hashing (`bcryptjs`)
- `dotenv` for environment configuration
- `cors` + JSON body parsing

Entry point: `backend/src/index.js`

## How The Project Works (End-to-End)

1. The Flutter app calls the backend API (default: `http://localhost:5000/api`).
2. On login/register, the backend returns a **JWT token**.
3. The Flutter app stores the token in `SharedPreferences` and sends it as:
   `Authorization: Bearer <token>`
4. The backend middleware validates the JWT and attaches `req.userId` for protected actions.
5. Data is persisted in MongoDB:
   - `User` (credentials, role, score, level)
   - `Quiz` (category, questions, createdBy)
   - `Category` (title, icon, color, questionCount, order)

## Backend API (Summary)

Base URL: `http://localhost:5000/api`

### Auth

- `POST /auth/register` -> create account, returns `{ token, user }`
- `POST /auth/login` -> login, returns `{ token, user }`

### Quizzes

- `GET /quizzes` -> list quizzes
- `GET /quizzes/:id` -> quiz details
- `POST /quizzes` -> create quiz (requires JWT)
- `PUT /quizzes/:id` -> update quiz (requires JWT)
- `DELETE /quizzes/:id` -> delete quiz (requires JWT)

### Categories

- `GET /categories` -> list categories (sorted by `order`)
- `POST /categories` -> create category
- `PUT /categories/:id` -> update category
- `DELETE /categories/:id` -> delete category
- `POST /categories/reorder` -> reorder categories (updates `order`)

### Users (Admin + Leaderboard)

- `GET /users/leaderboard` -> top users by score (requires JWT)
- `GET /users` -> list users (requires JWT + admin)
- `PUT /users/:id` -> update user (requires JWT + admin)
- `DELETE /users/:id` -> delete user (requires JWT + admin)

## Data Model (MongoDB)

### User

- `username`, `email`, `password` (hashed)
- `role`: `user | admin` (default: `user`)
- `totalScore` (default: `0`)
- `level` (default: `1`)
- `profileImage` (optional)

### Quiz

- `title`, `description`, `category`
- `durationInMinutes`
- `questions[]` where each question has:
  - `questionText`
  - `options[]`: `{ text, isCorrect }`
  - `points`
- `createdBy` (User reference)

### Category

- `title` (unique)
- `iconName` (example: `public`, `science`, `calculate`)
- `colorHex` (example: `#6B38FB`)
- `questionCount` (kept in sync when quizzes change)
- `order` (for display ordering)

## Setup & Run (Local Development) (Mobile Only)

### Prerequisites

- Node.js (backend)
- Flutter SDK (frontend)
- A MongoDB instance:
  - Local MongoDB, or
  - MongoDB Atlas connection string

### 1) Backend Setup

From the repo root:

```powershell
cd backend
npm.cmd install
```

Create/update `backend/.env`:

```env
PORT=5000
MONGODB_URI=mongodb://localhost:27017/quizmaster
JWT_SECRET=replace_this_with_a_strong_secret
```

Run the API:

```powershell
npm.cmd start
```

The API should respond at `http://localhost:5000/`.

### 2) Seed Demo Data (Optional)

This project includes a seed script that creates sample categories/quizzes and an admin user:

```powershell
cd backend
node seeder.js
```

Seeded admin credentials (demo):

- Email: `admin@quizmaster.com`
- Password: `adminpassword123`

### 3) Frontend Setup

```powershell
cd frontend
flutter pub get
```

Run on Android emulator:

```powershell
flutter run
```

## Frontend ↔ Backend Connection Notes

The base API URL is defined in `frontend/lib/services/api_service.dart`:

- Android emulator: `http://10.0.2.2:5000/api`
- Real Android phone: use your computer LAN IP, for example `http://192.168.1.20:5000/api`

If you run the backend on a different machine or port, update `baseUrl` accordingly.

## Useful Dev Scripts (Backend)

These helper scripts exist in `backend/` for debugging:

- `node check_admin.js` (inspect seeded admin user)
- `node check_db.js` (quick connectivity check)
- `node check_quizzes.js` / `node check_last_quizzes.js` (inspect quizzes)

## Known Notes (Current Behavior)

- `PUT /api/users/:id` is **admin-only** in the backend (`auth` + `admin` middleware). If you want players to update their own score after a quiz, add a dedicated endpoint (example: `/users/me/score`) or relax this route.
- Quiz creation/update/delete is protected by JWT, but not restricted to admin users in the current API.

## Screens & Navigation (Frontend)

Routes are declared in `frontend/lib/main.dart`:

- `/` Welcome
- `/login` Login
- `/register` Register
- `/home` Player Home (categories + leaderboard + profile)
- `/quiz` Quiz runner
- `/result` Quiz results
- `/admin` Admin dashboard
