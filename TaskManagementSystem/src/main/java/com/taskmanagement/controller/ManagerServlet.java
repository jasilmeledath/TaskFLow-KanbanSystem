package com.taskmanagement.controller;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.http.*;

import com.taskmanagement.model.Project;
import com.taskmanagement.model.User;
import com.taskmanagement.service.ProjectService;
import com.taskmanagement.service.UserService;

public class ManagerServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // Load manager page with leads and projects
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"MANAGER".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        List<User> leads = UserService.getAllUsersByRole("LEAD");
        List<Project> projects = ProjectService.getAllProjects();

        request.setAttribute("leads", leads);
        request.setAttribute("projects", projects);
        request.getRequestDispatcher("manager.jsp").forward(request, response);
    }

    // Create or delete a Team Lead account
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"MANAGER".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("delete".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            UserService.deleteUser(id);
            response.sendRedirect("manager");
            return;
        }

        String username = request.getParameter("username").trim();
        String password = request.getParameter("password").trim();

        if (username.isEmpty() || password.isEmpty()) {
            response.sendRedirect("manager?error=1");
            return;
        }

        if (UserService.usernameExists(username)) {
            response.sendRedirect("manager?error=exists");
            return;
        }

        boolean created = UserService.createUser(username, password, "LEAD");
        response.sendRedirect(created ? "manager?success=1" : "manager?error=1");
    }
}