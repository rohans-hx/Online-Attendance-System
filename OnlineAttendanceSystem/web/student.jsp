<%@ page import="java.sql.Connection" %>
<%@ page import="java.sql.PreparedStatement" %>
<%@ page import="java.sql.ResultSet" %>
<%@ page import="com.attendance.DBConnection" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<%
    // Security Check: Redirect to login if user is not in session or not student
    String username = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");
    
    if (username == null || !"student".equals(role)) {
        response.sendRedirect("index.jsp");
        return; // Stop processing the page
    }
    
    // --- New Variables for Summary ---
    int totalPresent = 0;
    int totalAbsent = 0;
    int totalDays = 0;
    double percentage = 0.0;
    String percentageColor = "#000"; // Default color

    Connection con = null;
    PreparedStatement psSummary = null;
    ResultSet rsSummary = null;
    
    PreparedStatement psTable = null;
    ResultSet rsTable = null;
    
    try {
        con = DBConnection.createConnection();
        
        // --- 1. NEW QUERY for the Summary Box ---
        // This query efficiently calculates all the summary data we need in one go.
        String summarySql = "SELECT " +
                            "  SUM(CASE WHEN status = 'Present' THEN 1 ELSE 0 END) as present_count, " +
                            "  SUM(CASE WHEN status = 'Absent' THEN 1 ELSE 0 END) as absent_count, " +
                            "  COUNT(*) as total_count " +
                            "FROM attendance " +
                            "WHERE student_username = ?";
        
        psSummary = con.prepareStatement(summarySql);
        psSummary.setString(1, username);
        rsSummary = psSummary.executeQuery();
        
        if (rsSummary.next()) {
            totalPresent = rsSummary.getInt("present_count");
            totalAbsent = rsSummary.getInt("absent_count");
            totalDays = rsSummary.getInt("total_count");
            
            if (totalDays > 0) {
                percentage = ((double) totalPresent / totalDays) * 100.0;
            }
            
            if (percentage < 75.0) {
                percentageColor = "#dc3545"; // Red for low attendance
            } else {
                percentageColor = "#28a745"; // Green for good attendance
            }
        }
        
    } catch(Exception e) {
        // Handle exception for summary query
        e.printStackTrace();
    } finally {
        // Only close summary resources
        if(rsSummary != null) rsSummary.close();
        if(psSummary != null) psSummary.close();
        // Keep the connection 'con' open for the next query
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Student Dashboard</title>
    <link rel="stylesheet" href="style.css">
</head>
<body class="dashboard-page">
    <div class="header-nav">
        <h2>Welcome, <%= username %> (Student)</h2>
        <form action="LogoutServlet" method="post" style="display:inline;">
            <button type="submit" class="btn btn-logout">Logout</button>
        </form>
    </div>

    <!-- --- NEW: ATTENDANCE SUMMARY BOX --- -->
    <div class="summary-container">
        <h3>Your Attendance Summary</h3>
        <div class="summary-box-grid">
            <div class="summary-box">
                <span class="summary-title">Total Present</span>
                <span class="summary-value" style="color: #28a745;"><%= totalPresent %></span>
            </div>
            <div class="summary-box">
                <span class="summary-title">Total Absent</span>
                <span class="summary-value" style="color: #dc3545;"><%= totalAbsent %></span>
            </div>
            <div class="summary-box">
                <span class="summary-title">Overall Percentage</span>
                <span class="summary-value" style="color: <%= percentageColor %>;">
                    <%= String.format("%.2f%%", percentage) %>
                </span>
            </div>
        </div>
    </div>


    <div class="table-container">
        <h3>Your Detailed Record</h3>
        <table>
            <thead>
                <tr>
                    <th>Date</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <%
                    // --- 2. ORIGINAL QUERY for the Table ---
                    // This part remains mostly the same, but re-uses the 'con'
                    // and uses new variable names for PreparedStatement and ResultSet
                    try {
                        if (con == null || con.isClosed()) {
                           con = DBConnection.createConnection(); // Re-open if closed
                        }
                        
                        String tableSql = "SELECT att_date, status FROM attendance WHERE student_username = ? ORDER BY att_date DESC";
                        psTable = con.prepareStatement(tableSql);
                        psTable.setString(1, username);
                        rsTable = psTable.executeQuery();
                        
                        boolean recordsFound = false;
                        while(rsTable.next()) {
                            recordsFound = true;
                %>
                            <tr>
                                <td><%= rsTable.getDate("att_date") %></td>
                                <td class="status-<%= rsTable.getString("status").toLowerCase() %>">
                                    <%= rsTable.getString("status") %>
                                </td>
                            </tr>
                <%
                        }
                        
                        if (!recordsFound) {
                %>
                            <tr>
                                <td colspan="2">No attendance records found.</td>
                            </tr>
                <%
                        }
                        
                    } catch(Exception e) {
                        e.printStackTrace();
                        out.println("<tr><td colspan='2'>Error loading data: " + e.getMessage() + "</td></tr>");
                    } finally {
                        // Clean up all resources
                        if(rsTable != null) rsTable.close();
                        if(psTable != null) psTable.close();
                        if(con != null) con.close();
                    }
                %>
            </tbody>
        </table>
    </div>
</body>
</html>