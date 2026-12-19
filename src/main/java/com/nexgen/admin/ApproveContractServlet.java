package com.nexgen.admin;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/ApproveContractServlet")
public class ApproveContractServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminId") == null) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        int adminId = (Integer) session.getAttribute("adminId");

        String requestId = request.getParameter("requestId");
        String userId = request.getParameter("userId");
        String shopName = request.getParameter("shopName");
        String license = request.getParameter("license");
        String categories = request.getParameter("categories");
        String nrcNumber = request.getParameter("nrcNumber");
        String phoneNumber = request.getParameter("phoneNumber");
        String duration = request.getParameter("duration"); // ယခင် endDate အစား duration ကိုယူသည်

        if (requestId == null || userId == null || duration == null) {
            response.sendRedirect("contracts_management.jsp?error=invalid_data");
            return;
        }

        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            // 1. Sellers table
            String sellerSql = "INSERT INTO Sellers (seller_id, shop_name, business_license, categories, status, nrc_number, phone_number) " +
                               "VALUES (?, ?, ?, ?, 'Approved', ?, ?) " +
                               "ON DUPLICATE KEY UPDATE shop_name=?, business_license=?, categories=?, nrc_number=?, phone_number=?";

            try (PreparedStatement ps1 = con.prepareStatement(sellerSql)) {
                ps1.setInt(1, Integer.parseInt(userId));
                ps1.setString(2, shopName);
                ps1.setString(3, license);
                ps1.setString(4, categories);
                ps1.setString(5, nrcNumber);
                ps1.setString(6, phoneNumber);
                ps1.setString(7, shopName);
                ps1.setString(8, license);
                ps1.setString(9, categories);
                ps1.setString(10, nrcNumber);
                ps1.setString(11, phoneNumber);
                ps1.executeUpdate();
            }

            // 2. Contracts table: NOW() မှစ၍ duration အတိုင်း ရက်စွဲတွက်ချက်သည်
            String contractSql = "INSERT INTO Contracts (seller_id, admin_id, sign_date, end_date, nrc_number, phone_number) " +
                                 "VALUES (?, ?, NOW(), DATE_ADD(NOW(), INTERVAL ? YEAR), ?, ?) " +
                                 "ON DUPLICATE KEY UPDATE end_date=DATE_ADD(NOW(), INTERVAL ? YEAR), nrc_number=?, phone_number=?";

            try (PreparedStatement ps2 = con.prepareStatement(contractSql)) {
                int dur = Integer.parseInt(duration);
                ps2.setInt(1, Integer.parseInt(userId));
                ps2.setInt(2, adminId);
                ps2.setInt(3, dur);
                ps2.setString(4, nrcNumber);
                ps2.setString(5, phoneNumber);
                ps2.setInt(6, dur);
                ps2.setString(7, nrcNumber);
                ps2.setString(8, phoneNumber);
                ps2.executeUpdate();
            }

            // 3. Request status Update
            String updateSql = "UPDATE contract_requests SET status='Approved' WHERE id=?";
            try (PreparedStatement ps3 = con.prepareStatement(updateSql)) {
                ps3.setString(1, requestId);
                ps3.executeUpdate();
            }

            con.commit();
            response.sendRedirect("contracts_management.jsp?success=approved");

        } catch (Exception e) {
            if (con != null) try { con.rollback(); } catch (Exception ex) { ex.printStackTrace(); }
            e.printStackTrace();
            response.sendRedirect("contracts_management.jsp?error=failed");
        } finally {
            if (con != null) try { con.close(); } catch (Exception e) { e.printStackTrace(); }
        }
    }
}