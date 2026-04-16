<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.taskmanagement.model.Task" %>
<%@ page import="com.taskmanagement.service.TaskService" %>

<%
    String currentUser = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");

    if(currentUser == null){
        response.sendRedirect("login.jsp");
        return;
    }

    List<Task> tasks = TaskService.getAllTasks();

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
    <title>Kanban Board - TaskFlow</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');

        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        html { font-size: 15px; -webkit-font-smoothing: antialiased; }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: #0f0e17;
            color: #e8e6f0;
            min-height: 100vh;
            line-height: 1.6;
        }

        body::before {
            content: '';
            position: fixed;
            top: 0; left: 0; width: 100%; height: 100%;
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

        /* Main Content */
        .main-content { position: relative; z-index: 1; max-width: 1280px; margin: 0 auto; padding: 2rem; }
        .page-header { margin-bottom: 2rem; }
        .page-header h1 { font-size: 1.75rem; font-weight: 700; color: #e8e6f0; margin-bottom: 4px; }
        .page-header p { font-size: 0.93rem; color: #9894b8; }

        /* Stats */
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 1rem; margin-bottom: 2rem; }
        .stat-card {
            background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08);
            border-radius: 12px; padding: 1.25rem;
            display: flex; align-items: center; gap: 1rem;
            transition: all 0.25s ease;
        }
        .stat-card:hover { background: rgba(255,255,255,0.07); transform: translateY(-2px); box-shadow: 0 2px 8px rgba(0,0,0,0.3); }
        .stat-icon {
            width: 44px; height: 44px; border-radius: 8px;
            display: flex; align-items: center; justify-content: center; font-size: 1.2rem;
        }
        .stat-icon.todo { background: rgba(59,130,246,0.12); color: #3b82f6; }
        .stat-icon.progress { background: rgba(245,158,11,0.12); color: #f59e0b; }
        .stat-icon.done { background: rgba(16,185,129,0.12); color: #10b981; }
        .stat-icon.total { background: rgba(124,100,255,0.12); color: #7c64ff; }
        .stat-value { font-size: 1.5rem; font-weight: 700; color: #e8e6f0; line-height: 1.2; }
        .stat-label { font-size: 0.8rem; color: #9894b8; font-weight: 500; }

        /* Kanban Board */
        .kanban-board { display: grid; grid-template-columns: repeat(3, 1fr); gap: 1.25rem; margin-top: 1.5rem; }
        .kanban-column {
            background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px; padding: 1.25rem; min-height: 400px;
        }
        .column-header {
            display: flex; align-items: center; justify-content: space-between;
            margin-bottom: 1rem; padding-bottom: 0.75rem; border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .column-title {
            display: flex; align-items: center; gap: 8px;
            font-size: 0.87rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px;
        }
        .dot { width: 10px; height: 10px; border-radius: 50%; display: inline-block; }
        .dot.todo { background: #3b82f6; box-shadow: 0 0 8px rgba(59,130,246,0.4); }
        .dot.progress { background: #f59e0b; box-shadow: 0 0 8px rgba(245,158,11,0.4); }
        .dot.done { background: #10b981; box-shadow: 0 0 8px rgba(16,185,129,0.4); }
        .count {
            font-size: 0.73rem; font-weight: 600; padding: 2px 8px;
            border-radius: 12px; background: rgba(255,255,255,0.06); color: #9894b8;
        }

        /* Task Cards */
        .task-card {
            background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.08);
            border-radius: 12px; padding: 1rem; margin-bottom: 0.75rem;
            transition: all 0.25s ease; animation: fadeSlideIn 0.3s ease forwards;
        }
        .task-card:hover {
            background: rgba(255,255,255,0.07); border-color: rgba(255,255,255,0.12);
            transform: translateY(-2px); box-shadow: 0 2px 8px rgba(0,0,0,0.3);
        }
        .task-title { font-size: 0.93rem; font-weight: 600; color: #e8e6f0; margin-bottom: 6px; }
        .task-desc { font-size: 0.8rem; color: #9894b8; margin-bottom: 10px; line-height: 1.5; }
        .task-meta { display: flex; align-items: center; justify-content: space-between; margin-top: 10px; }
        .task-assignee { display: flex; align-items: center; gap: 6px; font-size: 0.78rem; color: #6b6590; }
        .mini-avatar {
            width: 22px; height: 22px; border-radius: 50%;
            background: linear-gradient(135deg, #7c64ff, #3b82f6);
            display: inline-flex; align-items: center; justify-content: center;
            font-size: 0.6rem; font-weight: 700; color: #fff;
        }
        .task-date { font-size: 0.73rem; color: #6b6590; }

        .badge-done {
            display: inline-flex; align-items: center; gap: 5px;
            padding: 3px 10px; font-size: 0.73rem; font-weight: 600;
            border-radius: 20px; text-transform: uppercase; letter-spacing: 0.3px;
            background: rgba(16,185,129,0.12); color: #10b981;
        }

        .empty-column {
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            padding: 2rem 1rem; color: #6b6590; font-size: 0.87rem; text-align: center;
        }
        .empty-column svg { width: 40px; height: 40px; margin-bottom: 8px; opacity: 0.3; }

        /* Buttons */
        .btn-sm {
            display: inline-flex; align-items: center; justify-content: center; gap: 6px;
            padding: 5px 12px; font-size: 0.78rem; font-weight: 600; font-family: inherit;
            border: none; border-radius: 8px; cursor: pointer; transition: all 0.15s ease;
            text-decoration: none; line-height: 1.4;
        }
        .btn-start {
            background: rgba(59,130,246,0.12); color: #3b82f6; border: 1px solid rgba(59,130,246,0.2);
        }
        .btn-start:hover { background: rgba(59,130,246,0.2); transform: translateY(-1px); }
        .btn-done-action {
            background: rgba(16,185,129,0.12); color: #10b981; border: 1px solid rgba(16,185,129,0.2);
        }
        .btn-done-action:hover { background: rgba(16,185,129,0.2); transform: translateY(-1px); }

        @keyframes fadeSlideIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        @media (max-width: 900px) { .kanban-board { grid-template-columns: 1fr; } .stats-grid { grid-template-columns: repeat(2, 1fr); } }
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
            <li><a href="kanban.jsp" class="active">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/></svg>
                Board
            </a></li>
            <% if("LEAD".equals(role)) { %>
            <li><a href="lead.jsp">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M12 4v16m8-8H4"/></svg>
                Create Tasks
            </a></li>
            <% } %>
            <% if("MANAGER".equals(role)) { %>
            <li><a href="manager">
                <svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"/></svg>
                Manage
            </a></li>
            <% } %>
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
            <h1>Kanban Board</h1>
            <p>Track and manage your team's workflow</p>
        </div>

        <!-- Stats -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon total">
                    <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M19 11H5m14 0a2 2 0 012 2v6a2 2 0 01-2 2H5a2 2 0 01-2-2v-6a2 2 0 012-2m14 0V9a2 2 0 00-2-2M5 11V9a2 2 0 012-2m0 0V5a2 2 0 012-2h6a2 2 0 012 2v2M7 7h10"/></svg>
                </div>
                <div class="stat-info">
                    <div class="stat-value"><%= tasks.size() %></div>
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
        </div>

        <!-- Kanban Board -->
        <div class="kanban-board">
            <!-- TODO Column -->
            <div class="kanban-column">
                <div class="column-header">
                    <div class="column-title">
                        <span class="dot todo"></span>
                        To Do
                    </div>
                    <span class="count"><%= todoCount %></span>
                </div>

                <% boolean hasTodo = false; %>
                <% for(Task t : tasks) {
                    if("TODO".equals(t.getStatus())) {
                        hasTodo = true;
                %>
                    <div class="task-card">
                        <div class="task-title"><%= t.getTitle() %></div>
                        <% if(t.getProjectName() != null && !t.getProjectName().isEmpty()) { %>
                            <div style="margin-top:4px;">
                                <span style="display:inline-flex;padding:2px 8px;font-size:0.7rem;font-weight:600;border-radius:10px;background:rgba(20,184,166,0.12);color:#14b8a6;">
                                    📁 <%= t.getProjectName() %>
                                </span>
                            </div>
                        <% } %>
                        <% if(t.getDescription() != null && !t.getDescription().isEmpty()) { %>
                            <div class="task-desc"><%= t.getDescription() %></div>
                        <% } %>
                        <div class="task-meta">
                            <div class="task-date">
                                <% if(t.getCreatedAt() != null) { %>
                                    <%= new java.text.SimpleDateFormat("MMM dd").format(t.getCreatedAt()) %>
                                <% } %>
                            </div>
                            <a href="task?action=start&id=<%= t.getId() %>" class="btn-sm btn-start">
                                <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><polygon points="5,3 19,12 5,21"/></svg>
                                Start
                            </a>
                        </div>
                    </div>
                <% }} %>
                <% if(!hasTodo) { %>
                    <div class="empty-column">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.5"><path stroke-linecap="round" stroke-linejoin="round" d="M20 13V6a2 2 0 00-2-2H6a2 2 0 00-2 2v7m16 0v5a2 2 0 01-2 2H6a2 2 0 01-2-2v-5m16 0h-2.586a1 1 0 00-.707.293l-2.414 2.414a1 1 0 01-.707.293h-3.172a1 1 0 01-.707-.293l-2.414-2.414A1 1 0 006.586 13H4"/></svg>
                        No tasks to do
                    </div>
                <% } %>
            </div>

            <!-- IN PROGRESS Column -->
            <div class="kanban-column">
                <div class="column-header">
                    <div class="column-title">
                        <span class="dot progress"></span>
                        In Progress
                    </div>
                    <span class="count"><%= progressCount %></span>
                </div>

                <% boolean hasProgress = false; %>
                <% for(Task t : tasks) {
                    if("IN_PROGRESS".equals(t.getStatus())) {
                        hasProgress = true;
                %>
                    <div class="task-card">
                        <div class="task-title"><%= t.getTitle() %></div>
                        <% if(t.getProjectName() != null && !t.getProjectName().isEmpty()) { %>
                            <div style="margin-top:4px;">
                                <span style="display:inline-flex;padding:2px 8px;font-size:0.7rem;font-weight:600;border-radius:10px;background:rgba(20,184,166,0.12);color:#14b8a6;">
                                    📁 <%= t.getProjectName() %>
                                </span>
                            </div>
                        <% } %>
                        <% if(t.getDescription() != null && !t.getDescription().isEmpty()) { %>
                            <div class="task-desc"><%= t.getDescription() %></div>
                        <% } %>
                        <div class="task-meta">
                            <div class="task-assignee">
                                <span class="mini-avatar"><%= t.getAssignedTo() != null ? t.getAssignedTo().substring(0,1).toUpperCase() : "?" %></span>
                                <%= t.getAssignedTo() %>
                            </div>
                            <% if(currentUser.equals(t.getAssignedTo())) { %>
                                <a href="task?action=done&id=<%= t.getId() %>" class="btn-sm btn-done-action">
                                    <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="2"><path stroke-linecap="round" stroke-linejoin="round" d="M5 13l4 4L19 7"/></svg>
                                    Done
                                </a>
                            <% } %>
                        </div>
                    </div>
                <% }} %>
                <% if(!hasProgress) { %>
                    <div class="empty-column">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.5"><path stroke-linecap="round" stroke-linejoin="round" d="M13 10V3L4 14h7v7l9-11h-7z"/></svg>
                        No tasks in progress
                    </div>
                <% } %>
            </div>

            <!-- DONE Column -->
            <div class="kanban-column">
                <div class="column-header">
                    <div class="column-title">
                        <span class="dot done"></span>
                        Done
                    </div>
                    <span class="count"><%= doneCount %></span>
                </div>

                <% boolean hasDone = false; %>
                <% for(Task t : tasks) {
                    if("DONE".equals(t.getStatus())) {
                        hasDone = true;
                %>
                    <div class="task-card">
                        <div class="task-title"><%= t.getTitle() %></div>
                        <% if(t.getProjectName() != null && !t.getProjectName().isEmpty()) { %>
                            <div style="margin-top:4px;">
                                <span style="display:inline-flex;padding:2px 8px;font-size:0.7rem;font-weight:600;border-radius:10px;background:rgba(20,184,166,0.12);color:#14b8a6;">
                                    📁 <%= t.getProjectName() %>
                                </span>
                            </div>
                        <% } %>
                        <% if(t.getDescription() != null && !t.getDescription().isEmpty()) { %>
                            <div class="task-desc"><%= t.getDescription() %></div>
                        <% } %>
                        <div class="task-meta">
                            <div class="task-assignee">
                                <span class="mini-avatar"><%= t.getAssignedTo() != null ? t.getAssignedTo().substring(0,1).toUpperCase() : "?" %></span>
                                <%= t.getAssignedTo() %>
                            </div>
                            <span class="badge-done">Completed</span>
                        </div>
                    </div>
                <% }} %>
                <% if(!hasDone) { %>
                    <div class="empty-column">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor" stroke-width="1.5"><path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
                        No completed tasks
                    </div>
                <% } %>
            </div>
        </div>
    </div>

</body>
</html>