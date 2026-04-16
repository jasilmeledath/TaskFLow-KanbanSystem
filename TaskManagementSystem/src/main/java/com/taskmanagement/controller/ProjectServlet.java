package com.taskmanagement.controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.*;

import com.taskmanagement.service.ProjectService;

public class ProjectServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"MANAGER".equals(session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        if ("create".equals(action)) {
            String name = request.getParameter("name").trim();
            String description = request.getParameter("description");
            if (description != null) description = description.trim();

            if (name.isEmpty()) {
                response.sendRedirect("manager?error=project-name");
                return;
            }
            boolean created = ProjectService.createProject(name, description != null ? description : "");
            response.sendRedirect(created ? "manager?success=project" : "manager?error=1");

        } else if ("assign".equals(action)) {
            int projectId = Integer.parseInt(request.getParameter("projectId"));
            String leadUsername = request.getParameter("leadUsername").trim();
            ProjectService.assignProject(projectId, leadUsername);
            response.sendRedirect("manager?success=assigned");

        } else if ("delete".equals(action)) {
            int projectId = Integer.parseInt(request.getParameter("projectId"));
            ProjectService.deleteProject(projectId);
            response.sendRedirect("manager");

        } else {
            response.sendRedirect("manager");
        }
    }
}
