package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/WalletSignupServlet")
public class WalletSingupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 🎯 ၁။ JSP Form ထဲက name="email" နဲ့ name="kpay_number" အတိုင်း ကွက်တိ ပြန်ဖတ်ခြင်း
        String email = request.getParameter("email");
        String kpayNumber = request.getParameter("kpay_number"); // 💡 ဤနေရာတွင် underscore (_) ပြင်လိုက်ပါပြီ

        // Input Validation - Email မပါလာလျှင် Error ပြန်မောင်းမည်
        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect("wallet_singup.jsp?error=Required fields are missing.");
            return;
        }

        double initialBalance = 0.00;
        int userId = 0;
        String username = "";

        // 🎯 ၂။ Database တွင်း လုပ်ဆောင်ချက်များ စတင်ခြင်း
        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                response.sendRedirect("wallet_singup.jsp?error=Database connection failed.");
                return;
            }

            // (က) Users Table ထဲမှာ ဒီ Email ရှိမရှိ စစ်ပြီး user_id နဲ့ username ကို Dynamic ဆွဲထုတ်မယ်
            String userSql = "SELECT user_id, username FROM Users WHERE email = ?";
            try (PreparedStatement userPstmt = con.prepareStatement(userSql)) {
                userPstmt.setString(1, email.trim());
                try (ResultSet rs = userPstmt.executeQuery()) {
                    if (rs.next()) {
                        userId = rs.getInt("user_id");
                        username = rs.getString("username");
                    }
                }
            }

            // အကယ်၍ အကောင့်မရှိသေးရင် Form ဆီ ပြန်မောင်းမည်
            if (userId == 0) {
                response.sendRedirect("wallet_singup.jsp?error=No core user account found with this email.");
                return;
            }

            // (ခ) Wallets Table ထဲမှာ Duplicate ဖြစ်မဖြစ် ထပ်စစ်မည်
            String checkWalletSql = "SELECT wallet_id FROM Wallets WHERE user_id = ?";
            try (PreparedStatement checkPstmt = con.prepareStatement(checkWalletSql)) {
                checkPstmt.setInt(1, userId);
                try (ResultSet rsCheck = checkPstmt.executeQuery()) {
                    if (rsCheck.next()) {
                        response.sendRedirect("wallet_singup.jsp?error=Wallet already activated for this account.");
                        return;
                    }
                }
            }

            // (ဂ) ဒေတာသစ်ကို Wallets Table ထဲသို့ Insert လုပ်မည်
            String insertWalletSql = "INSERT INTO Wallets (user_id, balance, kpay_number) VALUES (?, ?, ?)";
            try (PreparedStatement insertPstmt = con.prepareStatement(insertWalletSql)) {
                insertPstmt.setInt(1, userId);
                insertPstmt.setDouble(2, initialBalance);
                insertPstmt.setString(3, (kpayNumber != null && !kpayNumber.trim().isEmpty()) ? kpayNumber.trim() : "Not Linked");
                insertPstmt.executeUpdate();
            }

            // 🎯 ၃။ အောင်မြင်သွားပါက Session ထဲသို့ အချက်အလက်များ ထည့်သွင်းမည်
            HttpSession session = request.getSession();
            session.setAttribute("userEmail", email.trim());
            session.setAttribute("username", username);

            // 🎯 ၄။ Role အလိုက် Dashboard သို့ လမ်းကြောင်းခွဲပေးခြင်း (Smart Routing)
            String roleSql = "SELECT role FROM Users WHERE user_id = ?";
            try (PreparedStatement rolePstmt = con.prepareStatement(roleSql)) {
                rolePstmt.setInt(1, userId);
                try (ResultSet rsRole = rolePstmt.executeQuery()) {
                    if (rsRole.next()) {
                        String userRole = rsRole.getString("role");

                        if (userRole != null && "Seller".equalsIgnoreCase(userRole.trim())) {
                            response.sendRedirect("seller_dashboard.jsp?success=Wallet successfully activated!");
                        } else {
                            response.sendRedirect("home.jsp?success=Wallet activated!");
                        }
                    } else {
                        response.sendRedirect("login.jsp?error=User record missing during routing.");
                    }
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("wallet_singup.jsp?error=Database error: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("wallet_singup.jsp?error=An unexpected error occurred.");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("wallet_singup.jsp");
    }
}