<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>
<%
    // အကယ်၍ session check လိုအပ်ရင် ဒီနေရာမှာ ထည့်ပါ
    // if (session.getAttribute("userRole") == null || !session.getAttribute("userRole").equals("Admin")) { ... }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>User Management</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <style>
        /* Glassmorphism Styles */
        .glass-card { 
            background: rgba(255, 255, 255, 0.03); 
            backdrop-filter: blur(15px); 
            border: 1px solid rgba(255, 255, 255, 0.1); 
            border-radius: 20px;
        }
        .table-row-hover:hover { background: rgba(255, 255, 255, 0.05); }
        .badge { font-size: 10px; font-weight: 700; padding: 4px 10px; border-radius: 20px; text-transform: uppercase; }
    </style>
</head>
<body class="bg-[#0b0f19] text-white p-6">

    <div class="max-w-6xl mx-auto">
        <h1 class="text-3xl font-bold mb-8">User Management System</h1>
        
        <div class="glass-card overflow-hidden">
            <table class="w-full text-left border-collapse">
                <thead>
                    <tr class="border-b border-white/10 text-slate-400 uppercase text-[10px] font-bold tracking-widest">
                        <th class="px-8 py-5">User</th>
                        <th class="px-8 py-5">Role</th>
                        <th class="px-8 py-5">Status</th>
                        <th class="px-8 py-5 text-right">Actions</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-white/5">
                    <%
                        try (Connection conn = DBConnection.getConnection();
                             Statement stmt = conn.createStatement();
                             ResultSet rs = stmt.executeQuery("SELECT * FROM Users")) {
                             while(rs.next()) {
                                 boolean isActive = "Active".equalsIgnoreCase(rs.getString("status"));
                    %>
                    <tr class="table-row-hover transition-all">
                        <td class="px-8 py-5">
                            <div class="font-semibold"><%= rs.getString("username") %></div>
                            <div class="text-xs text-slate-500"><%= rs.getString("email") %></div>
                        </td>
                        <td class="px-8 py-5 text-slate-300"><%= rs.getString("role") %></td>
                        <td class="px-8 py-5">
                            <span class="badge <%= isActive ? "bg-green-500/10 text-green-400" : "bg-red-500/10 text-red-400" %>">
                                <%= rs.getString("status") %>
                            </span>
                        </td>
                        <td class="px-8 py-5 text-right">
                            <% if(isActive) { %>
                                <form action="SuspendUserServlet" method="POST" class="inline">
                                    <input type="hidden" name="userId" value="<%= rs.getInt("user_id") %>">
                                    <button type="submit" class="text-xs px-4 py-2 bg-yellow-500/10 text-yellow-500 rounded-lg hover:bg-yellow-500/20 transition">Suspend</button>
                                </form>
                            <% } else { %>
                                <form action="ActivateUserServlet" method="POST" class="inline">
                                    <input type="hidden" name="userId" value="<%= rs.getInt("user_id") %>">
                                    <button type="submit" class="text-xs px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 transition">Activate</button>
                                </form>
                            <% } %>
                        </td>
                    </tr>
                    <% } } catch(Exception e) { e.printStackTrace(); } %>
                </tbody>
            </table>
        </div>
    </div>

</body>
</html>