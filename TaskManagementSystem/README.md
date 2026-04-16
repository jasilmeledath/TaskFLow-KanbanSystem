# Task Management Kanban System

A role-based task management web application built with **Java Servlets, JSP, JDBC, MySQL, and Apache Tomcat 9**. The project follows an MVC-style structure and implements a simplified Kanban workflow where tasks move through **TODO → IN_PROGRESS → DONE** states.

## Project Overview

This project is not a generic CRUD app. It is a **project/task workflow system** inspired by Kanban. The goal is to let different roles interact with the same project in different ways:

* **Manager** creates and manages Team Leads
* **Team Lead** creates tasks for a project and monitors progress
* **Developer / Member** picks tasks from the board and moves them through the workflow

The UI can be simple, because the focus is on the backend logic, servlet flow, session handling, role-based access, and database persistence.

## Core Concept

The application represents work as a Kanban-style flow:

* **TODO** → task is available to be picked
* **IN_PROGRESS** → task is currently being worked on
* **DONE** → task is completed

Tasks can be self-picked by developers. When a task is started, it becomes assigned to the logged-in user. When completed, its status changes to DONE.

## Roles and Responsibilities

### Manager

* Logs in using database-backed authentication
* Creates Team Lead accounts
* Can later manage projects and oversee the system
* Sees manager dashboard

### Team Lead

* Logs in using the same login system
* Creates tasks for the board
* Assigns or manages work visibility
* Sees lead dashboard

### Developer / Member

* Logs in using the same login system
* Views the Kanban board
* Picks a TODO task and moves it to IN_PROGRESS
* Marks an IN_PROGRESS task as DONE
* Sees only tasks relevant to the board and their session state

## Workflow

### 1. Authentication

* User enters username and password on `login.jsp`
* `LoginServlet` receives the POST request
* `UserService` checks credentials from MySQL using JDBC
* If login succeeds:

  * a session is created
  * username and role are stored in session
  * user is redirected to the correct dashboard
* If login fails:

  * the user is redirected back to login with an error flag

### 2. Role-Based Redirect

After successful login, the application redirects based on role:

* `MANAGER` → `manager.jsp`
* `LEAD` → `lead.jsp`
* `MEMBER` → `kanban.jsp`

### 3. Kanban Workflow

* `kanban.jsp` loads all tasks from `TaskService` or database-backed task storage
* Tasks are grouped by status:

  * TODO
  * IN_PROGRESS
  * DONE
* A developer can click **Start** on a TODO task

  * the task becomes `IN_PROGRESS`
  * the logged-in user becomes the assigned owner
* A developer can click **Done** on an IN_PROGRESS task they own

  * the task becomes `DONE`

### 4. Task Creation

* Team Lead can create new tasks from `lead.jsp`
* New tasks are added to the TODO state
* They appear on the Kanban board automatically

### 5. Logout

* Logout invalidates the session
* User is redirected to the login page
* Protected pages check session state before displaying content

## Architecture

The project follows a simple MVC-style structure:

* **Model**: Java POJO classes such as `User` and `Task`
* **View**: JSP files such as `login.jsp`, `kanban.jsp`, `lead.jsp`, `manager.jsp`
* **Controller**: Servlets such as `LoginServlet`, `TaskServlet`, `LogoutServlet`, `AdminServlet`
* **Service**: Business logic classes such as `UserService` and `TaskService`
* **Util**: Database helper classes such as `DBConnection`

## Suggested Package Structure

```text
src/main/java/com/taskmanagement/
├── controller/
│   ├── LoginServlet.java
│   ├── TaskServlet.java
│   ├── LogoutServlet.java
│   └── AdminServlet.java
├── model/
│   ├── User.java
│   └── Task.java
├── service/
│   ├── UserService.java
│   └── TaskService.java
└── util/
    └── DBConnection.java

src/main/webapp/
├── login.jsp
├── kanban.jsp
├── lead.jsp
├── manager.jsp
└── WEB-INF/
```

## Database Tables

### users

Stores application users and their roles.

```sql
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    password VARCHAR(50) NOT NULL,
    role VARCHAR(20) NOT NULL
);
```

### tasks

Stores Kanban tasks.

```sql
CREATE TABLE tasks (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL,
    assigned_to VARCHAR(50)
);
```

### projects (planned / optional enhancement)

For a more advanced version, tasks can belong to projects.

```sql
CREATE TABLE projects (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL,
    assigned_to VARCHAR(50)
);
```

## Technology Stack

* **Java**
* **Servlets**
* **JSP**
* **JDBC**
* **MySQL**
* **Apache Tomcat 9**
* **HTML / CSS**

## How It Works Internally

### Login Flow

1. User submits form in `login.jsp`
2. `LoginServlet.doPost()` receives data
3. `UserService.login()` queries MySQL
4. If user exists:

   * create `HttpSession`
   * store `username` and `role`
   * redirect based on role
5. If user does not exist:

   * redirect back to login page with an error

### Kanban Flow

1. `kanban.jsp` reads task list
2. Tasks are displayed by status columns
3. Clicking **Start** changes task state to `IN_PROGRESS`
4. Clicking **Done** changes task state to `DONE`
5. The page refreshes and shows updated task flow

### Lead Flow

1. Lead logs in
2. Lead opens `lead.jsp`
3. Lead creates a new task
4. Task is added to the TODO list
5. Developers see it in Kanban board

### Logout Flow

1. User clicks logout
2. Session is invalidated
3. User is sent back to login page

## Development Status

### Completed

* Project setup in Eclipse
* Tomcat 9 setup
* MySQL connection through JDBC
* Database login working
* Session-based login flow
* Kanban board rendering
* Task state transitions
* Lead task creation flow
* Logout flow

### Planned / Future Enhancements

* Replace remaining hardcoded parts with full database logic
* Add `project_id` to tasks
* Add full manager-created lead account workflow
* Add project completion flow
* Add task reporting to manager
* Add better UI styling later
* Add optional drag-and-drop Kanban behavior later

## Notes for Future Development

* Keep **servlet logic** in controller classes
* Keep **database queries** inside service/DAO classes
* Keep **UI code** in JSP files
* Use **session checks** on every protected page
* Use **PreparedStatement** for all SQL queries
* Avoid putting business logic directly into JSP files

## Example Login Credentials

If seeded into the database:

* Manager: `manager / 1234`
* Lead: `lead / 1234`
* Member: `user / 1234`

## Summary

This project is a **role-based Kanban task management system** with a strong backend focus. It demonstrates:

* servlet-based request handling
* JSP-based views
* JDBC database access
* session management
* role-based navigation
* workflow/state transitions for tasks

The main objective is to build a clean, understandable, and extendable backend system rather than a polished frontend-heavy app.
