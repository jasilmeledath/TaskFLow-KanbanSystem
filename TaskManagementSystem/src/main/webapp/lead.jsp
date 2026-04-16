<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.taskmanagement.model.Task" %>
<%@ page import="com.taskmanagement.model.User" %>
<%@ page import="com.taskmanagement.model.Project" %>
<%@ page import="com.taskmanagement.service.TaskService" %>
<%@ page import="com.taskmanagement.service.ProjectService" %>

<%
    String currentUser = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");

    if(role == null || !"LEAD".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Data loaded by LeadServlet
    List<Task> tasks = (List<Task>) request.getAttribute("tasks");
    List<User> members = (List<User>) request.getAttribute("members");
    List<Project> myProjects = (List<Project>) request.getAttribute("myProjects");

    // Fallback if accessed directly
    if (tasks == null) tasks = TaskService.getAllTasks();
    if (members == null) members = new java.util.ArrayList<User>();
    if (myProjects == null) myProjects = ProjectService.getProjectsByLead(currentUser);

    int totalTasks = tasks.size();
    int todoCount = 0, progressCount = 0, doneCount = 0;
    for(Task t : tasks) {
        if("TODO".equals(t.getStatus())) todoCount++;
        else if("IN_PROGRESS".equals(t.getStatus())) progressCount++;
        else if("DONE".equals(t.getStatus())) doneCount++;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Team Lead Dashboard - TaskFlow</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');

        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        html { font-size: 15px; -webkit-font-smoothing: antialiased; }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: #0f0e17; color: #e8e6f0; min-height: 100vh; line-height: 1.6;
        }

        body::before {
            content: ''; position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background:
                radial-gradient(ellipse at 20% 0%, rgba(124,100,255,0.08) 0%, transparent 50%),
                radial-gradient(ellipse at 80% 100%, rgba(59,130,246,0.06) 0%, transparent 50%),
                radial-gradient(ellipse at 50% 50%, rgba(16,185,129,0.03) 0%, transparent 70%);
            pointer-events: none; z-index: 0;
        }

        a { text-decoration: none; }

        /* Navbar */
        .navbar {
            position: sticky; top: 0; z-index: 100;
            display: flex; align-items: center; justify-content: space-between;
            padding: 0 2rem; height: 64px;
            background: rgba(15,14,23,0.85);
            backdrop-filter: blur(20px); -webkit-backdrop-filter: blur(20px);
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .navbar-brand {
            display: flex; align-items: center; gap: 10px;
            font-weight: 700; font-size: 1.15rem; color: #e8e6f0; text-decoration: none;
        }
        .navbar-brand svg { width: 28px; height: 28px; color: #7c64ff; }
        .navbar-nav { display: flex; align-items: center; gap: 6px; list-style: none; }
        .navbar-nav a {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 7px 14px; font-size: 0.87rem; font-weight: 500;
            color: #9894b8; border-radius: 8px; transition: all 0.15s ease;
        }
        .navbar-nav a:hover, .navbar-nav a.active { color: #e8e6f0; background: rgba(255,255,255,0.07); }
        .navbar-user { display: flex; align-items: center; gap: 12px; }
        .user-info { text-align: right; }
        .user-name { font-size: 0.87rem; font-weight: 600; color: #e8e6f0; }
        .user-role { font-size: 0.73rem; font-weight: 500; color: #7c64ff; text-transform: uppercase; letter-spacing: 0.5px; }
        .avatar {
            width: 36px; height: 36px; border-radius: 50%;
            background: linear-gradient(135deg, #7c64ff, #3b82f6);
            display: flex; align-items: center; justify-content: center;
            font-size: 0.87rem; font-weight: 700; color: #fff;
        }
        .btn-logout {
            display: inline-flex; align-items: center; padding: 6px 14px;
            font-size: 0.83rem; font-weight: 600; font-family: inherit;
            background: transparent; color: #ef4444; border: 1px solid rgba(239,68,68,0.15);
            border-radius: 8px; cursor: pointer; transition: all 0.15s ease;
        }
        .btn-logout:hover { background: rgba(239,68,68,0.12); }

        /* Main */
        .main-content { position: relative; z-index: 1; max-width: 1280px; margin: 0 auto; padding: 2rem; }
        .page-header { margin-bottom: 2rem; }
        .page-header h1 { font-size: 1.75rem; font-weight: 700; color: #e8e6f0; margin-bottom: 4px; }
        .page-header p { font-size: 0.93rem; color: #9894b8; }

        /* Stats */
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 1rem; margin-bottom: 2rem; }
        .stat-card {
            background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08);
            border-radius: 12px; padding: 1.25rem;
            display: flex; align-items: center; gap: 1rem; transition: all 0.25s ease;
        }
        .stat-card:hover { background: rgba(255,255,255,0.07); transform: translateY(-2px); }
        .stat-icon {
            width: 44px; height: 44px; border-radius: 8px;
            display: flex; align-items: center; justify-content: center;
        }
        .stat-icon.todo { background: rgba(59,130,246,0.12); color: #3b82f6; }
        .stat-icon.progress { background: rgba(245,158,11,0.12); color: #f59e0b; }
        .stat-icon.done { background: rgba(16,185,129,0.12); color: #10b981; }
        .stat-icon.total { background: rgba(124,100,255,0.12); color: #7c64ff; }
        .stat-icon.members { background: rgba(99,102,241,0.12); color: #6366f1; }
        .stat-value { font-size: 1.5rem; font-weight: 700; color: #e8e6f0; line-height: 1.2; }
        .stat-label { font-size: 0.8rem; color: #9894b8; font-weight: 500; }

        /* Alerts */
        .alert {
            display: flex; align-items: center; gap: 10px;
            padding: 12px 16px; border-radius: 8px; font-size: 0.87rem; font-weight: 500;
            margin-bottom: 1.25rem; animation: fadeSlideIn 0.3s ease forwards;
        }
        .alert-success { background: rgba(16,185,129,0.12); color: #10b981; border: 1px solid rgba(16,185,129,0.2); }
        .alert-error { background: rgba(239,68,68,0.12); color: #ef4444; border: 1px solid rgba(239,68,68,0.2); }

        /* Grid */
        .grid-2 { display: grid; grid-template-columns: 1fr 2fr; gap: 1.5rem; margin-bottom: 2rem; }

        /* Glass Card */
        .glass-card {
            background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px; padding: 1.5rem;
        }
        .card-header {
            display: flex; align-items: center; justify-content: space-between;
            margin-bottom: 1.25rem; padding-bottom: 1rem; border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .card-header h2 { font-size: 1.1rem; font-weight: 600; color: #e8e6f0; }
        .badge-lead {
            display: inline-flex; padding: 3px 10px; font-size: 0.73rem; font-weight: 600;
            border-radius: 20px; background: rgba(124,100,255,0.12); color: #7c64ff;
        }
        .badge-member {
            display: inline-flex; padding: 3px 10px; font-size: 0.73rem; font-weight: 600;
            border-radius: 20px; background: rgba(99,102,241,0.12); color: #6366f1;
        }

        /* Section Title */
        .section-title {
            font-size: 1.2rem; font-weight: 700; color: #e8e6f0;
            margin-bottom: 1rem; padding-bottom: 0.5rem;
            border-bottom: 1px solid rgba(255,255,255,0.06);
            display: flex; align-items: center; gap: 8px;
        }

        /* Form */
        .form-group { margin-bottom: 1rem; }
        .form-group label { display: block; font-size: 0.83rem; font-weight: 500; color: #9894b8; margin-bottom: 6px; }
        .form-control {
            width: 100%; padding: 10px 14px; font-size: 0.87rem; font-family: inherit;
            color: #e8e6f0; background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.08); border-radius: 8px; outline: none;
            transition: all 0.15s ease;
        }
        .form-control:focus { border-color: rgba(124,100,255,0.5); box-shadow: 0 0 0 3px rgba(124,100,255,0.1); }
        .form-control::placeholder { color: #6b6590; }
        textarea.form-control { resize: vertical; min-height: 80px; }

        .btn-primary {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            width: 100%; padding: 10px; font-size: 0.87rem; font-weight: 600; font-family: inherit;
            border: none; border-radius: 8px; cursor: pointer; transition: all 0.15s ease;
            background: #7c64ff; color: #fff; box-shadow: 0 2px 10px rgba(124,100,255,0.3);
        }
        .btn-primary:hover { background: #6b50ff; transform: translateY(-1px); }

        .btn-secondary {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            width: 100%; padding: 10px; font-size: 0.87rem; font-weight: 600; font-family: inherit;
            border: none; border-radius: 8px; cursor: pointer; transition: all 0.15s ease;
            background: #6366f1; color: #fff; box-shadow: 0 2px 10px rgba(99,102,241,0.3);
        }
        .btn-secondary:hover { background: #4f46e5; transform: translateY(-1px); }

        /* Table */
        .data-table { width: 100%; border-collapse: separate; border-spacing: 0; }
        .data-table th {
            text-align: left; padding: 10px 14px; font-size: 0.78rem; font-weight: 600;
            color: #6b6590; text-transform: uppercase; letter-spacing: 0.5px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .data-table td { padding: 12px 14px; font-size: 0.87rem; color: #e8e6f0; border-bottom: 1px solid rgba(255,255,255,0.03); }
        .data-table tbody tr { transition: background 0.15s ease; }
        .data-table tbody tr:hover { background: rgba(255,255,255,0.07); }
        .data-table tbody tr:last-child td { border-bottom: none; }

        .badge-todo { display: inline-flex; padding: 3px 10px; font-size: 0.73rem; font-weight: 600; border-radius: 20px; background: rgba(59,130,246,0.12); color: #3b82f6; }
        .badge-progress { display: inline-flex; padding: 3px 10px; font-size: 0.73rem; font-weight: 600; border-radius: 20px; background: rgba(245,158,11,0.12); color: #f59e0b; }
        .badge-done { display: inline-flex; padding: 3px 10px; font-size: 0.73rem; font-weight: 600; border-radius: 20px; background: rgba(16,185,129,0.12); color: #10b981; }

        .btn-danger {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            padding: 5px 12px; font-size: 0.78rem; font-weight: 600; font-family: inherit;
            border: 1px solid rgba(239,68,68,0.2); border-radius: 8px; cursor: pointer;
            transition: all 0.15s ease; background: rgba(239,68,68,0.12); color: #ef4444;
            text-decoration: none;
        }
        .btn-danger:hover { background: rgba(239,68,68,0.2); transform: translateY(-1px); }

        .mini-avatar {
            width: 28px; height: 28px; border-radius: 50%;
            background: linear-gradient(135deg, #7c64ff, #3b82f6);
            display: inline-flex; align-items: center; justify-content: center;
            font-size: 0.7rem; font-weight: 700; color: #fff;
        }

        .empty-column {
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            padding: 2rem 1rem; color: #6b6590; font-size: 0.87rem; text-align: center;
        }

        @keyframes fadeSlideIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @media (max-width: 900px) { .grid-2 { grid-template-columns: 1fr; } .stats-grid { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 600px) { .main-content { padding: 1rem; } .navbar { padding: 0 1rem; } .stats-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>

    <!-- Navbar -->
    <nav class="navbar">
        <a href="#" class="navbar-brand">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                <path stroke-linecap="round" stroke-linejoin="round" d="M9 17V7m0 10a2 2 0 01-2 2H5a2 2 0 01-2-2V7a2 2 0 012-2h2a2 2 0 012 2m0 10a2 2 0 002 2h2a2 2 0 002-2M9 7a2 2 0 012-2h2a2 2 0 012 2m0 10V7m0 10a2 2 0 002 2h2a2 2 0 002-2V7a2 2 0 00-2-2h-2a2 2 0 00-2 2"/>
            </svg>
            TaskFlow
        </a>
        <ul class="navbar-nav">
            <li><a href="kanban.jsp">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/></svg>
                Board
            </a></li>
            <li><a href="lead" class="active">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M12 4v16m8-8H4"/></svg>
                Dashboard
            </a></li>
        </ul>
        <div class="navbar-user">
            <div class="user-info">
                <div class="user-name"><%= currentUser %></div>
                <div class="user-role"><%= role %></div>
            </div>
            <div class="avatar"><%= currentUser.substring(0,1).toUpperCase() %></div>
            <a href="logout" class="btn-logout">Logout</a>
        </div>
    </nav>

    <!-- Main Content -->
    <div class="main-content">
        <div class="page-header">
            <h1>Team Lead Dashboard</h1>
            <p>Create tasks, manage members, and oversee your team</p>
        </div>

        <!-- Stats -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon total">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= totalTasks %></div>
                    <div class="stat-label">Total Tasks</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon todo">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6l4 2"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= todoCount %></div>
                    <div class="stat-label">To Do</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon progress">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M13 10V3L4 14h7v7l9-11h-7z"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= progressCount %></div>
                    <div class="stat-label">In Progress</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon done">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= doneCount %></div>
                    <div class="stat-label">Completed</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon members">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= members.size() %></div>
                    <div class="stat-label">Members</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:rgba(20,184,166,0.12);color:#14b8a6;">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M3 7v10a2 2 0 002 2h14a2 2 0 002-2V9a2 2 0 00-2-2h-6l-2-2H5a2 2 0 00-2 2z"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= myProjects.size() %></div>
                    <div class="stat-label">My Projects</div>
                </div>
            </div>
        </div>

        <!-- Alerts -->
        <% if("member".equals(request.getParameter("success"))) { %>
            <div class="alert alert-success">
                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
                Developer/Member created successfully!
            </div>
        <% } %>
        <% if("exists".equals(request.getParameter("error"))) { %>
            <div class="alert alert-error">
                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
                Username already exists. Please choose a different one.
            </div>
        <% } else if(request.getParameter("error") != null) { %>
            <div class="alert alert-error">
                <svg xmlns="http://www.w3.org/2000/svg" width="18" height="18" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
                Something went wrong. Please try again.
            </div>
        <% } %>

        <!-- ===== TASK SECTION ===== -->
        <div class="section-title">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/></svg>
            Task Management
        </div>
        <div class="grid-2">
            <!-- Create Task Form -->
            <div class="glass-card">
                <div class="card-header">
                    <h2>New Task</h2>
                </div>
                <form action="task" method="post">
                    <div class="form-group">
                        <label for="proj-select">Project</label>
                        <% if(myProjects.isEmpty()) { %>
                            <div style="padding:10px;font-size:0.85rem;color:#ef4444;background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.15);border-radius:8px;">
                                No projects assigned yet. Ask your manager to assign a project.
                            </div>
                        <% } else { %>
                        <select id="proj-select" name="projectId" class="form-control" required>
                            <option value="">-- Select Project --</option>
                            <% for(Project proj : myProjects) { %>
                                <option value="<%= proj.getId() %>"><%= proj.getName() %></option>
                            <% } %>
                        </select>
                        <% } %>
                    </div>
                    <div class="form-group">
                        <label for="title">Task Title</label>
                        <input type="text" id="title" name="title" class="form-control" placeholder="Enter task title" required>
                    </div>
                    <div class="form-group">
                        <label for="description">Description</label>
                        <textarea id="description" name="description" class="form-control" placeholder="Describe the task (optional)" rows="3"></textarea>
                    </div>
                    <button type="submit" class="btn-primary" <%= myProjects.isEmpty() ? "disabled style='opacity:0.5;cursor:not-allowed;'" : "" %>>
                        <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M12 4v16m8-8H4"/></svg>
                        Create Task
                    </button>
                </form>
            </div>

            <!-- Task List -->
            <div class="glass-card">
                <div class="card-header">
                    <h2>All Tasks</h2>
                    <span class="badge-lead"><%= totalTasks %> tasks</span>
                </div>

                <% if(tasks.isEmpty()) { %>
                    <div class="empty-column">No tasks yet. Create your first task!</div>
                <% } else { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Title</th>
                                <th>Project</th>
                                <th>Status</th>
                                <th>Assigned To</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for(Task t : tasks) { %>
                                <tr>
                                    <td><strong><%= t.getTitle() %></strong></td>
                                    <td>
                                        <% if(t.getProjectName() != null && !t.getProjectName().isEmpty()) { %>
                                            <span style="display:inline-flex;padding:2px 8px;font-size:0.72rem;font-weight:600;border-radius:12px;background:rgba(20,184,166,0.12);color:#14b8a6;"><%= t.getProjectName() %></span>
                                        <% } else { %>
                                            <span style="color:#6b6590;">—</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if("TODO".equals(t.getStatus())) { %>
                                            <span class="badge-todo">To Do</span>
                                        <% } else if("IN_PROGRESS".equals(t.getStatus())) { %>
                                            <span class="badge-progress">In Progress</span>
                                        <% } else { %>
                                            <span class="badge-done">Done</span>
                                        <% } %>
                                    </td>
                                    <td><%= t.getAssignedTo() != null ? t.getAssignedTo() : "—" %></td>
                                    <td>
                                        <a href="task?action=delete&id=<%= t.getId() %>" class="btn-danger"
                                           onclick="showConfirm('Delete this task?', this.href); return false;">
                                            <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/></svg>
                                            Delete
                                        </a>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>

        <!-- ===== MEMBER SECTION ===== -->
        <div class="section-title" style="margin-top: 1rem;">
            <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M18 9v3m0 0v3m0-3h3m-3 0h-3m-2-5a4 4 0 11-8 0 4 4 0 018 0zM3 20a6 6 0 0112 0v1H3v-1z"/></svg>
            Team Members
        </div>
        <div class="grid-2">
            <!-- Create Member Form -->
            <div class="glass-card">
                <div class="card-header">
                    <h2>Add Developer</h2>
                </div>
                <form action="lead" method="post">
                    <div class="form-group">
                        <label for="mem-username">Username</label>
                        <input type="text" id="mem-username" name="username" class="form-control" placeholder="Enter username" required>
                    </div>
                    <div class="form-group">
                        <label for="mem-password">Password</label>
                        <input type="password" id="mem-password" name="password" class="form-control" placeholder="Enter password" required>
                    </div>
                    <button type="submit" class="btn-secondary">
                        <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M18 9v3m0 0v3m0-3h3m-3 0h-3m-2-5a4 4 0 11-8 0 4 4 0 018 0zM3 20a6 6 0 0112 0v1H3v-1z"/></svg>
                        Create Member
                    </button>
                </form>
            </div>

            <!-- Members List -->
            <div class="glass-card">
                <div class="card-header">
                    <h2>Developers / Members</h2>
                    <span class="badge-member"><%= members.size() %> members</span>
                </div>

                <% if(members.isEmpty()) { %>
                    <div class="empty-column">No members yet. Add your first developer!</div>
                <% } else { %>
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Username</th>
                                <th>Role</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for(User u : members) { %>
                                <tr>
                                    <td>#<%= u.getId() %></td>
                                    <td>
                                        <div style="display:flex;align-items:center;gap:8px;">
                                            <span class="mini-avatar"><%= u.getUsername().substring(0,1).toUpperCase() %></span>
                                            <strong><%= u.getUsername() %></strong>
                                        </div>
                                    </td>
                                    <td><span class="badge-member">Developer</span></td>
                                    <td>
                                        <form action="lead" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="delete-member">
                                            <input type="hidden" name="id" value="<%= u.getId() %>">
                                            <button type="button" class="btn-danger"
                                                    onclick="showConfirmForm('Delete this member? This cannot be undone.', this.closest('form'))">
                                                <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/></svg>
                                                Delete
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>
    </div>

<!-- ===== Custom Confirm Modal ===== -->
<div id="confirmModal" style="
    display:none; position:fixed; inset:0; z-index:9999;
    background:rgba(0,0,0,0.6); backdrop-filter:blur(6px);
    align-items:center; justify-content:center;">
    <div style="
        background:#1a1826; border:1px solid rgba(255,255,255,0.12);
        border-radius:16px; padding:2rem; width:100%; max-width:380px;
        margin:1rem; box-shadow:0 20px 60px rgba(0,0,0,0.6);
        animation:modalIn 0.2s cubic-bezier(0.16,1,0.3,1) forwards;">
        <div style="display:flex;align-items:center;gap:12px;margin-bottom:1rem;">
            <div style="
                width:40px;height:40px;border-radius:10px;flex-shrink:0;
                background:rgba(239,68,68,0.12);color:#ef4444;
                display:flex;align-items:center;justify-content:center;">
                <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                </svg>
            </div>
            <div>
                <div style="font-size:1rem;font-weight:700;color:#e8e6f0;margin-bottom:2px;">Confirm Delete</div>
                <div id="confirmMessage" style="font-size:0.85rem;color:#9894b8;"></div>
            </div>
        </div>
        <div style="display:flex;gap:10px;margin-top:1.5rem;">
            <button onclick="closeConfirm()" style="
                flex:1;padding:10px;font-size:0.87rem;font-weight:600;font-family:inherit;
                background:rgba(255,255,255,0.06);color:#9894b8;
                border:1px solid rgba(255,255,255,0.1);border-radius:8px;
                cursor:pointer;transition:all 0.15s ease;"
                onmouseover="this.style.background='rgba(255,255,255,0.1)'"
                onmouseout="this.style.background='rgba(255,255,255,0.06)'">Cancel</button>
            <button id="confirmBtn" onclick="executeConfirm()" style="
                flex:1;padding:10px;font-size:0.87rem;font-weight:600;font-family:inherit;
                background:#ef4444;color:#fff;
                border:none;border-radius:8px;
                cursor:pointer;transition:all 0.15s ease;box-shadow:0 2px 10px rgba(239,68,68,0.3);"
                onmouseover="this.style.background='#dc2626'"
                onmouseout="this.style.background='#ef4444'">Delete</button>
        </div>
    </div>
</div>

<style>
@keyframes modalIn {
    from { opacity:0; transform:scale(0.92) translateY(10px); }
    to   { opacity:1; transform:scale(1) translateY(0); }
}
</style>

<script>
var _confirmAction = null;

function showConfirm(msg, href) {
    document.getElementById('confirmMessage').textContent = msg;
    _confirmAction = function() { window.location.href = href; };
    var m = document.getElementById('confirmModal');
    m.style.display = 'flex';
}

function showConfirmForm(msg, form) {
    document.getElementById('confirmMessage').textContent = msg;
    _confirmAction = function() { form.submit(); };
    var m = document.getElementById('confirmModal');
    m.style.display = 'flex';
}

function closeConfirm() {
    document.getElementById('confirmModal').style.display = 'none';
    _confirmAction = null;
}

function executeConfirm() {
    if (_confirmAction) _confirmAction();
    closeConfirm();
}

// Close on backdrop click
document.getElementById('confirmModal').addEventListener('click', function(e) {
    if (e.target === this) closeConfirm();
});
// Close on Escape
document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') closeConfirm();
});
</script>

</body>
</html>