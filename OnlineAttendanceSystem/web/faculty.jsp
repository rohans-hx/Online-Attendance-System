<%@ page contentType="text/html; charset=UTF-8" %>
<%
    // Security Check: Redirect to login if user is not in session or not faculty
    String username = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");
    
    if (username == null || !"faculty".equals(role)) {
        response.sendRedirect("index.jsp");
        return; // Stop processing the page
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Faculty Dashboard</title>
    <link rel="stylesheet" href="style.css">
</head>
<body class="dashboard-page">
    <div class="header-nav">
        <h2>Welcome, <%= username %> (Faculty)</h2>
        <form action="LogoutServlet" method="post" style="display:inline;">
            <button type="submit" class="btn btn-logout">Logout</button>
        </form>
    </div>

    <div class="form-container">
        <h3>Mark Student Attendance</h3>
        <form action="MarkAttendanceServlet" method="post">
            <div class="input-group">
                <label for="student_username">Student Username:</label>
                <input type="text" id="student_username" name="student_username" required>
            </div>
            <div class="input-group">
                <label for="att_date">Date:</label>
                <input type="date" id="att_date" name="att_date" required>
            </div>
            <div class="input-group">
                <label for="status">Status:</label>
                <select id="status" name="status">
                    <option value="Present">Present</option>
                    <option value="Absent">Absent</option>
                </select>
            </div>
            <button type="submit" class="btn">Submit Attendance</button>
        </form>
        
        <!-- Display success/error message -->
        <%
            String message = (String) request.getAttribute("message");
            if (message != null) {
        %>
            <p class="success-message"><%= message %></p>
        <%
            }
            String attError = (String) request.getAttribute("attError");
            if (attError != null) {
        %>
            <p class="error-message"><%= attError %></p>
        <%
            }
        %>
    </div>
</body>
</html>