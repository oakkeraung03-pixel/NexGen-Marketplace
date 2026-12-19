package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/SubmitTopupServlet")
public class SubmitTopupServlet extends HttpServlet {
    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        String userEmail = (String) session.getAttribute("userEmail");

        if (userEmail == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        double amount = Double.parseDouble(request.getParameter("amount"));
        String kpayLast5 = request.getParameter("kpay_last_5");

        try (Connection con = DBConnection.getConnection()) {
            // ၁။ Email ကနေတစ်ဆင့် တင်တဲ့သူရဲ့ user_id ကို အရင်ရှာမယ်
            int userId = 0;
            String userSql = "SELECT user_id FROM Users WHERE email = ?";
            PreparedStatement uPstmt = con.prepareStatement(userSql);
            uPstmt.setString(1, userEmail);
            ResultSet rs = uPstmt.executeQuery();
            if (rs.next()) {
                userId = rs.getInt("user_id");
            }
            rs.close();
            uPstmt.close();

            // ၂။ TopupRequests table ထဲကို Data လှမ်းသွင်းမယ်
            String insertSql = "INSERT INTO TopupRequests (user_id, amount, kpay_last_5, status) VALUES (?, ?, ?, 'Pending')";
            PreparedStatement pStmt = con.prepareStatement(insertSql);
            pStmt.setInt(1, userId);
            pStmt.setDouble(2, amount);
            pStmt.setString(3, kpayLast5);

            pStmt.executeUpdate();
            pStmt.close();

            // အောင်မြင်ရင် success message နဲ့ Dashboard ကို ပြန်လွှတ်မယ်
            response.sendRedirect("wallet_management.jsp?success=Top-up request submitted successfully! Wait for Admin approval.");

        } catch (Exception e) {
            response.sendRedirect("wallet_management.jsp?error=Submission Error: " + e.getMessage());
        }
    }
}