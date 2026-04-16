package com.taskmanagement.controller;

import java.io.IOException;
import javax.servlet.ServletException;

import javax.servlet.http.*;

import com.taskmanagement.model.User;
import com.taskmanagement.service.UserService;


public class LoginServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	// HANDLE LOGIN
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		System.out.println("post login invoked");

		String username = request.getParameter("username").trim();
		String password = request.getParameter("password").trim();

		// DB LOGIN
		User user = UserService.login(username, password);

		//  Invalid user
		if (user == null) {
			response.sendRedirect("login.jsp?error=1");
			return;
		}

		//  Create session
		HttpSession session = request.getSession();
		session.setAttribute("username", user.getUsername());
		session.setAttribute("role", user.getRole());

		//  Redirect based on role (go through servlets, not JSP directly)
		switch (user.getRole()) {
			case "MANAGER":
				response.sendRedirect("manager");
				break;
			case "LEAD":
				response.sendRedirect("lead");
				break;
			default:
				response.sendRedirect("kanban.jsp");
				break;
		}
	}

	// JUST FOR TESTING DB CONNECTION
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		response.getWriter().println("Login endpoint is working. Use POST to login.");
	}
}