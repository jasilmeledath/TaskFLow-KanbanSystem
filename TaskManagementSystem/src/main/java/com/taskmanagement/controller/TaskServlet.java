package com.taskmanagement.controller;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.http.*;

import com.taskmanagement.model.Task;
import com.taskmanagement.service.TaskService;

public class TaskServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Handle task status changes (start, done) and delete
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
        	response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String idParam = request.getParameter("id");

        if (action == null || idParam == null) {
            response.sendRedirect("kanban.jsp");
            return;
        }

        int id = Integer.parseInt(idParam);
        String username = (String) session.getAttribute("username");
        String role = (String) session.getAttribute("role");

        if ("start".equals(action)) {
            TaskService.updateTaskStatus(id, "IN_PROGRESS", username);
            response.sendRedirect("kanban.jsp");

        } else if ("done".equals(action)) {
            Task task = TaskService.getTaskById(id);
            if (task != null && username.equals(task.getAssignedTo())) {
                TaskService.updateTaskStatus(id, "DONE", username);
            }
            response.sendRedirect("kanban.jsp");

        } else if ("delete".equals(action)) {
            if ("LEAD".equals(role)) {
                TaskService.deleteTask(id);
            }
            response.sendRedirect("lead");

        } else {
            response.sendRedirect("kanban.jsp");
        }
    }

    // Handle new task creation (from Team Lead) with projectId
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"LEAD".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String title = request.getParameter("title").trim();
        String description = request.getParameter("description");
        String projectIdParam = request.getParameter("projectId");
        String createdBy = (String) session.getAttribute("username");

        if (title.isEmpty() || projectIdParam == null || projectIdParam.isEmpty()) {
            response.sendRedirect("lead?error=task");
            return;
        }

        int projectId = Integer.parseInt(projectIdParam);
        TaskService.createTask(title, description != null ? description.trim() : "", createdBy, projectId);
        response.sendRedirect("lead");
    }
}
