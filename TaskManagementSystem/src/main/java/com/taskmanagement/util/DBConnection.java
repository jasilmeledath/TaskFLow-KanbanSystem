package com.taskmanagement.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    private static final String URL = "jdbc:mysql://localhost:3306/task_management";
    private static final String USER = "root";
    private static final String PASSWORD = ""; // put your password if you set one

    public static Connection getConnection() {

        Connection conn = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("Database Connected Successfully ✅");
        } catch (Exception e) {
            e.printStackTrace();
        }

        return conn;
    }
}