package com.attendance;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/MarkAttendanceServlet")
public class MarkAttendanceServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        
        // Security check
        if (session == null || !"faculty".equals(session.getAttribute("role"))) {
            response.sendRedirect("index.jsp");
            return;
        }
        
        String studentUsername = request.getParameter("student_username");
        String date = request.getParameter("att_date"); // yyyy-MM-dd
        String status = request.getParameter("status");
        
        Connection con = null;
        PreparedStatement psCheckStudent = null;
        PreparedStatement psMark = null;
        ResultSet rs = null;

        try {
            con = DBConnection.createConnection();
            
            // 1. Check if the student username exists and has the role 'student'
            String checkSql = "SELECT * FROM users WHERE username = ? AND role = 'student'";
            psCheckStudent = con.prepareStatement(checkSql);
            psCheckStudent.setString(1, studentUsername);
            rs = psCheckStudent.executeQuery();
            
            if (rs.next()) {
                // Student exists, now mark attendance
                // Using INSERT ... ON DUPLICATE KEY UPDATE to prevent duplicates for same student on same day
                // To do this, we need a unique key on (student_username, att_date)
                // Let's just do a simple INSERT for this mini-project.
                // A better project would check if a record already exists.
                
                String insertSql = "INSERT INTO attendance (student_username, att_date, status) VALUES (?, ?, ?)";
                psMark = con.prepareStatement(insertSql);
                psMark.setString(1, studentUsername);
                psMark.setString(2, date);
                psMark.setString(3, status);
                
                int i = psMark.executeUpdate();
                
                if (i > 0) {
                    request.setAttribute("message", "Attendance for " + studentUsername + " marked successfully!");
                } else {
                    request.setAttribute("attError", "Failed to mark attendance.");
                }
                
            } else {
                // Student does not exist
                request.setAttribute("attError", "Student username '" + studentUsername + "' not found.");
            }

            RequestDispatcher rd = request.getRequestDispatcher("faculty.jsp");
            rd.forward(request, response);
            
        } catch (java.sql.SQLIntegrityConstraintViolationException e) {
             e.printStackTrace();
             request.setAttribute("attError", "Attendance for this student on this date may already be marked.");
             RequestDispatcher rd = request.getRequestDispatcher("faculty.jsp");
             rd.forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("attError", "Database error: " + e.getMessage());
            RequestDispatcher rd = request.getRequestDispatcher("faculty.jsp");
            rd.forward(request, response);
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception e) {}
            try { if (psCheckStudent != null) psCheckStudent.close(); } catch (Exception e) {}
            try { if (psMark != null) psMark.close(); } catch (Exception e) {}
            try { if (con != null) con.close(); } catch (Exception e) {}
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}