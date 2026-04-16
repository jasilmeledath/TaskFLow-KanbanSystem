package com.taskmanagement.service;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import com.taskmanagement.model.Project;
import com.taskmanagement.util.DBConnection;

public class ProjectService {

    // Create a new project
    public static boolean createProject(String name, String description) {
        boolean success = false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(true);
            String sql = "INSERT INTO projects (name, description, status) VALUES (?, ?, 'ACTIVE')";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, description);
            success = ps.executeUpdate() > 0;
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return success;
    }

    // Get all projects
    public static List<Project> getAllProjects() {
        List<Project> projects = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return projects;
            String sql = "SELECT * FROM projects ORDER BY created_at DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                projects.add(mapRow(rs));
            }
            rs.close(); ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return projects;
    }

    // Get projects assigned to a specific lead
    public static List<Project> getProjectsByLead(String leadUsername) {
        List<Project> projects = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return projects;
            String sql = "SELECT * FROM projects WHERE assigned_to = ? ORDER BY created_at DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, leadUsername);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                projects.add(mapRow(rs));
            }
            rs.close(); ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return projects;
    }

    // Assign a project to a lead
    public static boolean assignProject(int projectId, String leadUsername) {
        boolean success = false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(true);
            String sql = "UPDATE projects SET assigned_to = ? WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, leadUsername.isEmpty() ? null : leadUsername);
            ps.setInt(2, projectId);
            success = ps.executeUpdate() > 0;
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return success;
    }

    // Delete a project
    public static boolean deleteProject(int id) {
        boolean success = false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(true);
            String sql = "DELETE FROM projects WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            success = ps.executeUpdate() > 0;
            ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return success;
    }

    // Get a single project by ID
    public static Project getProjectById(int id) {
        Project project = null;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return null;
            String sql = "SELECT * FROM projects WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) project = mapRow(rs);
            rs.close(); ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return project;
    }

    // Count projects by lead
    public static int countByLead(String leadUsername) {
        int count = 0;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return 0;
            String sql = "SELECT COUNT(*) FROM projects WHERE assigned_to = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, leadUsername);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) count = rs.getInt(1);
            rs.close(); ps.close();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception e) {}
        }
        return count;
    }

    private static Project mapRow(ResultSet rs) throws SQLException {
        Project p = new Project();
        p.setId(rs.getInt("id"));
        p.setName(rs.getString("name"));
        p.setDescription(rs.getString("description"));
        p.setStatus(rs.getString("status"));
        p.setAssignedTo(rs.getString("assigned_to"));
        p.setCreatedAt(rs.getTimestamp("created_at"));
        return p;
    }
}
