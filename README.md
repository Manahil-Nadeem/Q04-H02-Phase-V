# Todo Application

This is a full-stack todo application with a React frontend and Node.js/Express backend.

## Features

- Create, read, update, and delete todos
- Mark todos as completed/incomplete
- View all todos in a clean interface
- Responsive design

## Tech Stack

### Backend
- Node.js
- Express.js
- PostgreSQL
- CORS

### Frontend
- React
- Vite
- Axios (for API calls)

## Setup Instructions

### Prerequisites
- Node.js (v14 or higher)
- PostgreSQL

### Backend Setup

1. Navigate to the backend directory:
   ```bash
   cd todo-backend
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Set up the database:
   - Create a PostgreSQL database named `todo_db`
   - Run the SQL commands in `init.sql` to create the todos table

4. Create a `.env` file in the backend root directory with the following variables:
   ```
   DB_HOST=localhost
   DB_USER=your_postgres_username
   DB_PASSWORD=your_postgres_password
   DB_NAME=todo_db
   DB_PORT=5432
   PORT=5000
   ```

5. Start the backend server:
   ```bash
   npm run dev
   ```

### Frontend Setup

1. Navigate to the frontend directory:
   ```bash
   cd todo-frontend
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Start the frontend development server:
   ```bash
   npm run dev
   ```

4. Open your browser and go to `http://localhost:3000`

## API Endpoints

- `GET /api/todos` - Get all todos
- `GET /api/todos/:id` - Get a specific todo
- `POST /api/todos` - Create a new todo
- `PUT /api/todos/:id` - Update a specific todo
- `DELETE /api/todos/:id` - Delete a specific todo

## Database Schema

The application uses a PostgreSQL database with a single table:

```sql
CREATE TABLE todos (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    completed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Running Tests

Coming soon...