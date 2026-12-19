package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/SuspendUserServlet")
public class SuspendUserServlet extends HttpServlet {
    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String userId = request.getParameter("userId");
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE Users SET status = 'Suspended' WHERE user_id = ?")) {
            ps.setString(1, userId);
            ps.executeUpdate();
            response.sendRedirect("user_management.jsp"); // ပြန်သွားမည့်နေရာ
        } catch (Exception e) { e.printStackTrace(); }
    }
}