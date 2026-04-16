package com.taskmanagement.service;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import com.taskmanagement.model.Task;
import com.taskmanagement.util.DBConnection;

public class TaskService {

    // Get all tasks (with project name via JOIN)
    public static List<Task> getAllTasks() {
        List<Task> tasks = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return tasks;
            String sql = "SELECT t.*, p.name AS project_name FROM tasks t " +
                         "LEFT JOIN projects p ON t.project_id = p.id " +
                         "ORDER BY t.created_at DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) { tasks.add(mapRow(rs)); }
            rs.close(); ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return tasks;
    }

    // Get tasks by project ID
    public static List<Task> getTasksByProject(int projectId) {
        List<Task> tasks = new ArrayList<>();
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return tasks;
            String sql = "SELECT t.*, p.name AS project_name FROM tasks t " +
                         "LEFT JOIN projects p ON t.project_id = p.id " +
                         "WHERE t.project_id = ? ORDER BY t.created_at DESC";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, projectId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) { tasks.add(mapRow(rs)); }
            rs.close(); ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return tasks;
    }

    // Get a single task by ID
    public static Task getTaskById(int id) {
        Task task = null;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return null;
            String sql = "SELECT t.*, p.name AS project_name FROM tasks t " +
                         "LEFT JOIN projects p ON t.project_id = p.id " +
                         "WHERE t.id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) task = mapRow(rs);
            rs.close(); ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return task;
    }

    // Create a new task under a project
    public static boolean createTask(String title, String description, String createdBy, int projectId) {
        boolean success = false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(true);
            String sql = "INSERT INTO tasks (title, description, status, created_by, project_id) VALUES (?, ?, 'TODO', ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, title);
            ps.setString(2, description);
            ps.setString(3, createdBy);
            ps.setInt(4, projectId);
            success = ps.executeUpdate() > 0;
            ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return success;
    }

    // Update task status and assigned user
    public static boolean updateTaskStatus(int id, String status, String assignedTo) {
        boolean success = false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(true);
            String sql = "UPDATE tasks SET status = ?, assigned_to = ? WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ps.setString(2, assignedTo);
            ps.setInt(3, id);
            success = ps.executeUpdate() > 0;
            ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return success;
    }

    // Delete a task
    public static boolean deleteTask(int id) {
        boolean success = false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return false;
            conn.setAutoCommit(true);
            String sql = "DELETE FROM tasks WHERE id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, id);
            success = ps.executeUpdate() > 0;
            ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return success;
    }

    // Count all tasks
    public static int countAll() {
        int count = 0;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return 0;
            String sql = "SELECT COUNT(*) FROM tasks";
            PreparedStatement ps = conn.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) count = rs.getInt(1);
            rs.close(); ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return count;
    }

    // Count tasks by status
    public static int countByStatus(String status) {
        int count = 0;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) return 0;
            String sql = "SELECT COUNT(*) FROM tasks WHERE status = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, status);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) count = rs.getInt(1);
            rs.close(); ps.close();
        } catch (Exception e) { e.printStackTrace(); }
        finally { try { if (conn != null) conn.close(); } catch (Exception e) {} }
        return count;
    }

    private static Task mapRow(ResultSet rs) throws SQLException {
        Task task = new Task();
        task.setId(rs.getInt("id"));
        task.setTitle(rs.getString("title"));
        task.setDescription(rs.getString("description"));
        task.setStatus(rs.getString("status"));
        task.setAssignedTo(rs.getString("assigned_to"));
        task.setCreatedBy(rs.getString("created_by"));
        task.setProjectId(rs.getInt("project_id"));
        task.setCreatedAt(rs.getTimestamp("created_at"));
        try { task.setProjectName(rs.getString("project_name")); } catch (Exception e) {}
        return task;
    }
}