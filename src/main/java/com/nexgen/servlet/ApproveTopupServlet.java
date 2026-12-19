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

@WebServlet("/ApproveTopupServlet")
public class ApproveTopupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("wallet_management.jsp");
    }

    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String reqIdParam = request.getParameter("request_id");

        if (reqIdParam == null || reqIdParam.isEmpty()) {
            response.sendRedirect("wallet_management.jsp?error=Missing Request ID.");
            return;
        }

        int requestId = Integer.parseInt(reqIdParam);
        Connection con = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false); // 🛑 Transaction Start

            int userId = 0;
            double amount = 0;
            int walletId = 0;

            // ၁။ Pending Request ရှိ၊ မရှိ စစ်ဆေးပြီး user_id နဲ့ amount ကို ယူမယ်
            String selectSql = "SELECT user_id, amount FROM TopupRequests WHERE request_id = ? AND status = 'Pending'";
            try (PreparedStatement pstmt = con.prepareStatement(selectSql)) {
                pstmt.setInt(1, requestId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        userId = rs.getInt("user_id");
                        amount = rs.getDouble("amount");
                    } else {
                        con.rollback();
                        response.sendRedirect("wallet_management.jsp?error=Request not found or already processed.");
                        return;
                    }
                }
            }

            // ၂။ 'wallet_id' မရှိရင် Transactions ထဲသွင်းရင် Error တက်မှာမို့လို့
            //    ဒီမှာ User ရဲ့ wallet_id ကိုပါ Database ကနေ တစ်ခါတည်း ရှာဖွေရယူမယ်
            String walletSql = "SELECT wallet_id FROM Wallets WHERE user_id = ?";
            try (PreparedStatement pstmt = con.prepareStatement(walletSql)) {
                pstmt.setInt(1, userId);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        walletId = rs.getInt("wallet_id");
                    } else {
                        con.rollback();
                        response.sendRedirect("wallet_management.jsp?error=User Wallet not found in system.");
                        return;
                    }
                }
            }

            // ၃။ TopupRequests Table မှာ Status ကို 'Approved' ပြောင်းမယ်
            String updateReqSql = "UPDATE TopupRequests SET status = 'Approved' WHERE request_id = ?";
            try (PreparedStatement pstmt = con.prepareStatement(updateReqSql)) {
                pstmt.setInt(1, requestId);
                pstmt.executeUpdate();
            }

            // ၄။ Wallets table မှာ balance ကို သွားပေါင်းပေးမယ်
            String updateWalletSql = "UPDATE Wallets SET balance = balance + ? WHERE user_id = ?";
            try (PreparedStatement pstmt = con.prepareStatement(updateWalletSql)) {
                pstmt.setDouble(1, amount);
                pstmt.setInt(2, userId);
                pstmt.executeUpdate();
            }

            // ၅။ Transactions Table ထဲမှာ Log အောင်မြင်ကြောင်း သွားမှတ်မယ်
            // ⚠️ (ဒီနေရာမှာ wallet_id ရော userid ရော နှစ်ခုလုံး စုံလင်စွာ ထည့်သွင်းပေးလိုက်ပါပြီ)
            String logTxSql = "INSERT INTO Transactions (userid, wallet_id, amount, type, status) VALUES (?, ?, ?, 'Deposit', 'Success')";
            try (PreparedStatement pstmt = con.prepareStatement(logTxSql)) {
                pstmt.setInt(1, userId);
                pstmt.setInt(2, walletId); // 🎯 Fix Error: wallet_id ပါ ကွက်တိ ထည့်ပေးလိုက်ပြီ
                pstmt.setDouble(3, amount);
                pstmt.executeUpdate();
            }

            con.commit(); // 🛑 Database Transaction Success
            response.sendRedirect("wallet_management.jsp?success=Successfully Approved! Fund credited to Seller account.");

        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try { con.rollback(); } catch (Exception ex) { ex.printStackTrace(); }
            }
            response.sendRedirect("wallet_management.jsp?error=System Error: " + e.getMessage());
        } finally {
            if (con != null) {
                try { con.close(); } catch (Exception e) { e.printStackTrace(); }
            }
        }
    }
}