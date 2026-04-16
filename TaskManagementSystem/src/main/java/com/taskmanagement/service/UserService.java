package com.taskmanagement.service;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import com.taskmanagement.model.User;
import com.taskmanagement.util.DBConnection;

public class UserService {

    // Authenticate user by username and password
    public static User login(String username, String password) {
        User user = null;
        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) return null;

            conn.setAutoCommit(true);
            String sql = "SELECT * FROM users WHERE username=? AND password=?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setRole(rs.getString("role"));
            }

            rs.close();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        return user;
    }

    // Create a new user (used by Manager to create leads, or leads to create members)
    public static boolean createUser(String username, String password, String role) {
        boolean success = false;
        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;

            conn.setAutoCommit(true);
            String sql = "INSERT INTO users (username, password, role) VALUES (?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            ps.setString(3, role);

            int rows = ps.executeUpdate();
            success = rows > 0;

            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        return success;
    }

    // Get all users by role
    public static List<User> getAllUsersByRole(String role) {
        List<User> users = new ArrayList<>();
        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) return users;

            String sql = "SELECT * FROM users WHERE role = ? ORDER BY id DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, role);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setRole(rs.getString("role"));
                users.add(user);
            }

            rs.close();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        return users;
    }

    // Check if username already exists
    public static boolean usernameExists(String username) {
        boolean exists = false;
        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;

            String sql = "SELECT id FROM users WHERE username = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ResultSet rs = ps.executeQuery();

            exists = rs.next();

            rs.close();
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        return exists;
    }

    // Delete user by ID
    public static boolean deleteUser(int id) {
        boolean success = false;
        Connection conn = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;

            conn.setAutoCommit(true);
            String sql = "DELETE FROM users WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);

            int rows = ps.executeUpdate();
            success = rows > 0;

            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }

        return success;
    }
}