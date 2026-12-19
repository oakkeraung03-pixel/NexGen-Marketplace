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

@WebServlet("/WalletLoginServlet")
public class WalletLoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.isEmpty() || password == null || password.isEmpty()) {
            response.sendRedirect("wallet_login.jsp?error=All fields are required.");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            // 🎯 Users Table ထဲက email, password_hash ကို စစ်မယ်၊ ပြီးတော့ Wallets ထဲမှာ ရှိမရှိပါ တွဲစစ်မယ်
            String loginSql = "SELECT u.user_id, w.wallet_id FROM Users u " +
                             "JOIN Wallets w ON u.user_id = w.user_id " +
                             "WHERE u.email = ? AND u.password_hash = ?";

            try (PreparedStatement pstmt = con.prepareStatement(loginSql)) {
                pstmt.setString(1, email);
                pstmt.setString(2, password); // ရိုးရိုး Password ကိုပဲ ပြန်သုံးပြီး တိုက်စစ်တာ

                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        // မှန်ကန်ရင် Wallet Session ပေးပြီး Terminal ဆီ လွှတ်မယ်
                        HttpSession session = request.getSession();
                        session.setAttribute("userEmail", email);
                        response.sendRedirect("wallet_management.jsp");
                    } else {
                        // အချက်အလက်မှားတာ သို့မဟုတ် Wallet သီးသန့်မဆောက်ရသေးတာ
                        response.sendRedirect("wallet_login.jsp?error=Invalid Credentials or Wallet not activated yet.");
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("wallet_login.jsp?error=Database Error: " + e.getMessage());
        }
    }
}