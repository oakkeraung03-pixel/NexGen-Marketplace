package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp; // 🎯 Java SQL Timestamp အသုံးပြုခြင်း

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/WalletTransferServlet")
public class WalletTransferServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String senderEmail = (String) session.getAttribute("userEmail");
        String recipientEmail = request.getParameter("recipientEmail");
        String amountStr = request.getParameter("transferAmount");

        // ၁။ Input Validation အခြေခံစစ်ဆေးခြင်း
        if (senderEmail == null || recipientEmail == null || amountStr == null || amountStr.trim().isEmpty()) {
            response.sendRedirect("seller_dashboard.jsp?error=Invalid transfer details.");
            return;
        }

        if (senderEmail.equalsIgnoreCase(recipientEmail.trim())) {
            response.sendRedirect("seller_dashboard.jsp?error=You cannot transfer funds to your own wallet.");
            return;
        }

        double transferAmount;
        try {
            transferAmount = Double.parseDouble(amountStr);
            if (transferAmount <= 0) {
                response.sendRedirect("seller_dashboard.jsp?error=Amount must be greater than zero.");
                return;
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("seller_dashboard.jsp?error=Invalid amount format.");
            return;
        }

        // Database Variables
        int senderUserId = 0;
        int senderWalletId = 0;
        double senderBalance = 0.0;

        int recipientUserId = 0;
        int recipientWalletId = 0;

        try (Connection con = DBConnection.getConnection()) {
            if (con == null) {
                response.sendRedirect("seller_dashboard.jsp?error=Database connection failed.");
                return;
            }

            // Transaction Auto-Commit ကို ပိတ်ထားမည် (ACID Compliance ဖြစ်စေရန်)
            con.setAutoCommit(false);

            // (က) Sender ရဲ့ user_id, wallet_id နှင့် လက်ရှိ Balance ကို ဆွဲထုတ်ပြီး Row Lock ချမည်
            String senderSql = "SELECT u.user_id, w.wallet_id, w.balance FROM Users u JOIN Wallets w ON u.user_id = w.user_id WHERE u.email = ? FOR UPDATE";
            try (PreparedStatement stmt = con.prepareStatement(senderSql)) {
                stmt.setString(1, senderEmail);
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) {
                        senderUserId = rs.getInt("user_id");
                        senderWalletId = rs.getInt("wallet_id");
                        senderBalance = rs.getDouble("balance");
                    }
                }
            }

            // ငွေလွှဲရန် လက်ကျန်ငွေ လုံလောက်မှု ရှိ/မရှိ စစ်ဆေးခြင်း
            if (senderBalance < transferAmount) {
                con.rollback();
                response.sendRedirect("seller_dashboard.jsp?error=Insufficient wallet balance.");
                return;
            }

            // (ခ) Recipient ရဲ့ user_id နှင့် wallet_id ကို ရှာဖွေခြင်း
            String recipientSql = "SELECT u.user_id, w.wallet_id FROM Users u JOIN Wallets w ON u.user_id = w.user_id WHERE u.email = ?";
            try (PreparedStatement stmt = con.prepareStatement(recipientSql)) {
                stmt.setString(1, recipientEmail.trim());
                try (ResultSet rs = stmt.executeQuery()) {
                    if (rs.next()) {
                        recipientUserId = rs.getInt("user_id");
                        recipientWalletId = rs.getInt("wallet_id");
                    }
                }
            }

            // Recipient အကောင့် သို့မဟုတ် Wallet မရှိလျှင် Rollback လုပ်မည်
            if (recipientUserId == 0 || recipientWalletId == 0) {
                con.rollback();
                response.sendRedirect("seller_dashboard.jsp?error=Recipient email not found or wallet not activated.");
                return;
            }

            // (ဂ) တကယ့် ငွေကြေးလွှဲပြောင်းမှု UPDATE Queries များ ပတ်ခြင်း
            // ၁။ Sender ထံမှ ငွေနှုတ်ခြင်း
            String deductSql = "UPDATE Wallets SET balance = balance - ? WHERE user_id = ?";
            try (PreparedStatement stmt = con.prepareStatement(deductSql)) {
                stmt.setDouble(1, transferAmount);
                stmt.setInt(2, senderUserId);
                stmt.executeUpdate();
            }

            // ၂။ Recipient ထံသို့ ငွေပေါင်းထည့်ခြင်း
            String addSql = "UPDATE Wallets SET balance = balance + ? WHERE user_id = ?";
            try (PreparedStatement stmt = con.prepareStatement(addSql)) {
                stmt.setDouble(1, transferAmount);
                stmt.setInt(2, recipientUserId);
                stmt.executeUpdate();
            }

            // 🎯 (ဃ) ငွေလွှဲလိုက်သည့် လက်ရှိ Server ရဲ့ အချိန်အတိအကျကို ဖမ်းယူခြင်း
            Timestamp currentTimestamp = new Timestamp(System.currentTimeMillis());

            // 🛠️ Schema Fix: မင်းရဲ့ DB Column အမှန်ဖြစ်တဲ့ 'timestamp' နေရာမှာ တန်ဖိုးဝင်အောင် ပြောင်းလဲပြင်ဆင်ထားပါတယ်
            String logSql = "INSERT INTO Transactions (userid, wallet_id, order_id, type, amount, status, timestamp) VALUES (?, ?, ?, ?, ?, ?, ?)";

            // Log 1: Sender ဘက်က ငွေထွက်သွားသည့်ပြကွက် (အနှုတ်ပြကွက် + လက်ရှိအချိန်)
            try (PreparedStatement stmt = con.prepareStatement(logSql)) {
                stmt.setInt(1, senderUserId);
                stmt.setInt(2, senderWalletId);
                stmt.setNull(3, java.sql.Types.INTEGER);
                stmt.setString(4, "Payment");
                stmt.setDouble(5, -transferAmount);
                stmt.setString(6, "Success");
                stmt.setTimestamp(7, currentTimestamp); // 🎯 timestamp Column ထဲသို့ သွင်းခြင်း
                stmt.executeUpdate();
            }

            // Log 2: Recipient ဘက်က ငွေဝင်လာသည့်ပြကွက် (အပေါင်းပြကွက် + လက်ရှိအချိန်)
            try (PreparedStatement stmt = con.prepareStatement(logSql)) {
                stmt.setInt(1, recipientUserId);
                stmt.setInt(2, recipientWalletId);
                stmt.setNull(3, java.sql.Types.INTEGER);
                stmt.setString(4, "Payment");
                stmt.setDouble(5, transferAmount);
                stmt.setString(6, "Success");
                stmt.setTimestamp(7, currentTimestamp); // 🎯 timestamp Column ထဲသို့ သွင်းခြင်း
                stmt.executeUpdate();
            }

            // အားလုံး အမှားအယွင်းမရှိလျှင် ဒေတာဘေ့စ်ထဲသို့ အပြီးသတ် Commit လုပ်မည်
            con.commit();
            response.sendRedirect("seller_dashboard.jsp?success=Successfully transferred " + transferAmount + " MMK to " + recipientEmail);

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("seller_dashboard.jsp?error=Database transaction failed: " + e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("seller_dashboard.jsp?error=An unexpected error occurred during wire transfer.");
        }
    }
}