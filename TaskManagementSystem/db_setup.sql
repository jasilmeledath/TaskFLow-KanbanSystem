-- ================================================
-- Task Management System - Database Reset Script
-- Run this to reset the database with projects support
-- ================================================

DROP DATABASE IF EXISTS task_management;
CREATE DATABASE task_management;
USE task_management;

-- ========================
-- Users Table
-- ========================
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(50) NOT NULL,
    role VARCHAR(20) NOT NULL
);

-- ========================
-- Projects Table
-- ========================
CREATE TABLE projects (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    assigned_to VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ========================
-- Tasks Table
-- ========================
CREATE TABLE tasks (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    status VARCHAR(20) NOT NULL DEFAULT 'TODO',
    assigned_to VARCHAR(50),
    created_by VARCHAR(50),
    project_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE SET NULL
);

-- ========================
-- Seed: Only Manager
-- ========================
INSERT INTO users (username, password, role) VALUES
('manager', '1234', 'MANAGER');
