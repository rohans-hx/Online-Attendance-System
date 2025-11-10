package com.attendance;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // Database credentials
    private static final String DB_URL = "jdbc:mysql://localhost:3306/attendance_db";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = ""; // Default XAMPP password is empty

    public static Connection createConnection() {
        Connection con = null;
        try {
            // 1. Register the driver
            // The new versions of JDBC (Type 4) auto-register the driver.
            // But to be safe, we can manually load it.
            Class.forName("com.mysql.cj.jdbc.Driver");
            
            // 2. Get the connection
            con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            
            System.out.println("Database connection successful!");
            
        } catch (ClassNotFoundException e) {
            System.out.println("MySQL JDBC Driver not found.");
            e.printStackTrace();
        } catch (SQLException e) {
            System.out.println("Database connection failed.");
            e.printStackTrace();
        }
        return con;
    }
}