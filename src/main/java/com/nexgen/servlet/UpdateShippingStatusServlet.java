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

@WebServlet("/UpdateShippingStatusServlet")
public class UpdateShippingStatusServlet extends HttpServlet {
    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int orderId = Integer.parseInt(request.getParameter("orderId"));

     // UpdateShippingStatusServlet.java ၏ doPost method တွင် ပြင်ရန်
        String sql = "UPDATE Orders SET shipping_info_status = 'Sent', escrow_status = 'Held_by_Admin' WHERE order_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            ps.executeUpdate();
            response.sendRedirect("escrow_management.jsp?msg=shipping_updated");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("escrow_management.jsp?error=update_failed");
        }
    }
}