# Phase V - Todo Chatbot Backend API Specification

## Overview
This document specifies the REST API endpoints for the Advanced Cloud Todo Chatbot backend service.

## Base URL
`http://todo-backend-service:8080/api/v1`

## Authentication
All endpoints require a valid JWT token in the Authorization header:
```
Authorization: Bearer <jwt_token>
```

## Endpoints

### 1. Tasks Management

#### GET /tasks
Retrieve all tasks with optional filtering and sorting

Query Parameters:
- `priority`: Filter by priority (low, medium, high)
- `tag`: Filter by tag
- `dueDateFrom`: Filter tasks due after date (YYYY-MM-DD)
- `dueDateTo`: Filter tasks due before date (YYYY-MM-DD)
- `status`: Filter by status (pending, completed, overdue)
- `search`: Full-text search across title and description
- `sort`: Sort by field (title, dueDate, priority, createdAt)
- `order`: Sort order (asc, desc)
- `page`: Page number (default: 1)
- `limit`: Items per page (default: 10, max: 100)

Response:
```json
{
  "data": [
    {
      "id": "task-uuid",
      "title": "Task Title",
      "description": "Task Description",
      "priority": "high",
      "tags": ["work", "important"],
      "dueDate": "2023-12-31T23:59:59Z",
      "recurrence": {
        "pattern": "daily|weekly|monthly|yearly",
        "interval": 1,
        "endDate": "2024-12-31T23:59:59Z"
      },
      "status": "pending",
      "createdAt": "2023-01-01T00:00:00Z",
      "updatedAt": "2023-01-01T00:00:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 100,
    "pages": 10
  }
}
```

#### POST /tasks
Create a new task

Request Body:
```json
{
  "title": "New Task",
  "description": "Task description",
  "priority": "medium",
  "tags": ["personal", "urgent"],
  "dueDate": "2023-12-31T23:59:59Z",
  "recurrence": {
    "pattern": "weekly",
    "interval": 1,
    "endDate": "2024-12-31T23:59:59Z"
  }
}
```

Response:
```json
{
  "id": "task-uuid",
  "title": "New Task",
  "description": "Task description",
  "priority": "medium",
  "tags": ["personal", "urgent"],
  "dueDate": "2023-12-31T23:59:59Z",
  "recurrence": {
    "pattern": "weekly",
    "interval": 1,
    "endDate": "2024-12-31T23:59:59Z"
  },
  "status": "pending",
  "createdAt": "2023-01-01T00:00:00Z",
  "updatedAt": "2023-01-01T00:00:00Z"
}
```

#### GET /tasks/{id}
Retrieve a specific task by ID

Response:
```json
{
  "id": "task-uuid",
  "title": "Task Title",
  "description": "Task Description",
  "priority": "high",
  "tags": ["work", "important"],
  "dueDate": "2023-12-31T23:59:59Z",
  "recurrence": {
    "pattern": "daily",
    "interval": 1,
    "endDate": "2024-12-31T23:59:59Z"
  },
  "status": "pending",
  "createdAt": "2023-01-01T00:00:00Z",
  "updatedAt": "2023-01-01T00:00:00Z"
}
```

#### PUT /tasks/{id}
Update a specific task

Request Body:
```json
{
  "title": "Updated Task Title",
  "description": "Updated description",
  "priority": "low",
  "tags": ["personal", "not-urgent"],
  "dueDate": "2024-01-31T23:59:59Z",
  "status": "completed"
}
```

Response:
```json
{
  "id": "task-uuid",
  "title": "Updated Task Title",
  "description": "Updated description",
  "priority": "low",
  "tags": ["personal", "not-urgent"],
  "dueDate": "2024-01-31T23:59:59Z",
  "recurrence": {
    "pattern": "daily",
    "interval": 1,
    "endDate": "2024-12-31T23:59:59Z"
  },
  "status": "completed",
  "createdAt": "2023-01-01T00:00:00Z",
  "updatedAt": "2023-01-02T10:30:00Z"
}
```

#### DELETE /tasks/{id}
Delete a specific task

Response: 204 No Content

#### POST /tasks/{id}/complete
Mark a task as completed

Response: 200 OK with updated task

#### POST /tasks/{id}/recurring/instances
Get instances of a recurring task

Query Parameters:
- `from`: Start date for instances (YYYY-MM-DD)
- `to`: End date for instances (YYYY-MM-DD)

Response:
```json
{
  "instances": [
    {
      "id": "instance-uuid",
      "taskId": "task-uuid",
      "originalDate": "2023-12-01T00:00:00Z",
      "actualDate": "2023-12-01T00:00:00Z",
      "status": "pending"
    }
  ]
}
```

### 2. Reminders Management

#### GET /reminders
Get all reminders for the authenticated user

Query Parameters:
- `dateFrom`: Filter reminders from date
- `dateTo`: Filter reminders to date
- `status`: Filter by status (pending, sent, dismissed)

Response:
```json
{
  "data": [
    {
      "id": "reminder-uuid",
      "taskId": "task-uuid",
      "taskTitle": "Task Title",
      "scheduledAt": "2023-12-31T09:00:00Z",
      "sentAt": null,
      "status": "pending",
      "method": "email|push|sms"
    }
  ]
}
```

#### POST /reminders/test
Test sending a reminder

Request Body:
```json
{
  "taskId": "task-uuid",
  "method": "email",
  "scheduledAt": "2023-12-31T09:00:00Z"
}
```

Response: 200 OK

### 3. Tags Management

#### GET /tags
Get all tags with usage count

Response:
```json
{
  "data": [
    {
      "name": "work",
      "count": 15
    },
    {
      "name": "personal",
      "count": 8
    }
  ]
}
```

#### POST /tags
Create a new tag

Request Body:
```json
{
  "name": "new-tag"
}
```

Response: 201 Created with tag object

### 4. Search

#### POST /search
Advanced search across tasks

Request Body:
```json
{
  "query": "meeting with john",
  "filters": {
    "priority": ["high", "medium"],
    "tags": ["work"],
    "dueDateRange": {
      "from": "2023-01-01",
      "to": "2023-12-31"
    },
    "status": ["pending"]
  },
  "sort": {
    "field": "dueDate",
    "order": "asc"
  },
  "page": 1,
  "limit": 10
}
```

Response:
```json
{
  "data": [...],
  "pagination": {...},
  "suggestions": ["john", "meeting", "work"]
}
```

## Dapr Integration

### Pub/Sub Subscriptions
The backend subscribes to the following Kafka topics:
- `task-events`: For task creation, updates, and deletions
- `reminders`: For reminder scheduling and notifications
- `task-updates`: For real-time task synchronization

### State Store Operations
The backend uses Dapr state store for:
- User preferences and settings
- Task metadata caching
- Session management

### Service Invocation
The backend invokes:
- Notification service for sending reminders
- Search service for indexing tasks
- Analytics service for usage metrics