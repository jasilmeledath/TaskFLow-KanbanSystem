package com.taskmanagement.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.*;

import com.taskmanagement.model.Project;
import com.taskmanagement.model.Task;
import com.taskmanagement.model.User;
import com.taskmanagement.service.ProjectService;
import com.taskmanagement.service.TaskService;
import com.taskmanagement.service.UserService;

public class LeadServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Load lead dashboard with assigned projects + tasks + members
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"LEAD".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String username = (String) session.getAttribute("username");

        List<Project> myProjects = ProjectService.getProjectsByLead(username);
        List<Task> tasks = TaskService.getAllTasks(); // filtered in JSP per project
        List<User> members = UserService.getAllUsersByRole("MEMBER");

        request.setAttribute("myProjects", myProjects);
        request.setAttribute("tasks", tasks);
        request.setAttribute("members", members);
        request.getRequestDispatcher("lead.jsp").forward(request, response);
    }

    // Handle member creation and member deletion
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"LEAD".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("delete-member".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            UserService.deleteUser(id);
            response.sendRedirect("lead");
            return;
        }

        String username = request.getParameter("username").trim();
        String password = request.getParameter("password").trim();

        if (username.isEmpty() || password.isEmpty()) {
            response.sendRedirect("lead?error=1");
            return;
        }

        if (UserService.usernameExists(username)) {
            response.sendRedirect("lead?error=exists");
            return;
        }

        boolean created = UserService.createUser(username, password, "MEMBER");
        response.sendRedirect(created ? "lead?success=member" : "lead?error=1");
    }
}
