package com.nexgen.chat;

import java.sql.Connection;
//import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import com.nexgen.util.DBConnection;

public class MessageDAO {

	private Connection getConnection() throws Exception {
	    return DBConnection.getConnection();
	}

    public List<MessageDTO> getChatHistory(String adminEmail, String sellerEmail) {
        List<MessageDTO> history = new ArrayList<>();
        String sql = "SELECT sender_email, receiver_email, sender_name, message_text FROM chats " +
                     "WHERE (sender_email = ? AND receiver_email = ?) " +
                     "OR (sender_email = ? AND receiver_email = ?) " +
                     "ORDER BY created_at ASC";

        try (Connection con = getConnection();
             PreparedStatement pstmt = con.prepareStatement(sql)) {

            pstmt.setString(1, adminEmail);
            pstmt.setString(2, sellerEmail);
            pstmt.setString(3, sellerEmail);
            pstmt.setString(4, adminEmail);

            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    MessageDTO msg = new MessageDTO();
                    // 🎯 အမှားပြင်ဆင်ချက်- Email ဟာ VARCHAR ဖြစ်လို့ getString နဲ့ပဲ ယူရပါမယ် Bro!
                    msg.setSenderId(rs.getString("sender_email"));
                    msg.setReceiverId(rs.getString("receiver_email"));
                    msg.setText(rs.getString("message_text"));
                    msg.setSenderName(rs.getString("sender_name"));
                    history.add(msg);
                }
            }
        } catch (Exception e) {
            System.out.println("❌ [DAO_HISTORY_ERROR] " + e.getMessage());
            e.printStackTrace();
        }
        return history;
    }
}