package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

import com.nexgen.model.User;
import com.nexgen.util.DBConnection;

public class UserDAO {

    public boolean registerCustomer(User user) {
        String insertUserSQL = "INSERT INTO Users (username, email, password_hash, role) VALUES (?, ?, ?, 'Customer')";
        String insertCustomerSQL = "INSERT INTO Customers (customer_id, shipping_address, phone_number) VALUES (?, ?, ?)";

        try (Connection conn = DBConnection.getConnection()) {
            // Transaction စတင်ခြင်း (အလုပ်နှစ်ခုလုံး အောင်မြင်မှ အတည်ပြုဖို့)
            conn.setAutoCommit(false);

            try (PreparedStatement psUser = conn.prepareStatement(insertUserSQL, Statement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, user.getUsername());
                psUser.setString(2, user.getEmail());
                psUser.setString(3, user.getPassword());
                psUser.executeUpdate();

                // ခုနက Insert လုပ်လိုက်တဲ့ User ရဲ့ ID ကို ယူခြင်း
                ResultSet rs = psUser.getGeneratedKeys();
                if (rs.next()) {
                    int userId = rs.getInt(1);

                    // Customer table ထဲကို data သွင်းခြင်း
                    try (PreparedStatement psCust = conn.prepareStatement(insertCustomerSQL)) {
                        psCust.setInt(1, userId);
                        psCust.setString(2, user.getAddress());
                        psCust.setString(3, user.getPhone());
                        psCust.executeUpdate();
                    }
                }

                conn.commit(); // အကုန်အောင်မြင်ရင် အတည်ပြုမယ်
                return true;
            } catch (SQLException e) {
                conn.rollback(); // တစ်ခုခုမှားရင် အကုန်ပြန်ဖျက်မယ်
                e.printStackTrace();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    public User loginUser(String username, String password) {
        String sql = "SELECT * FROM Users WHERE username = ? AND password_hash = ? AND role = 'Customer' AND status = 'Active'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("user_id"));
                user.setUsername(rs.getString("username"));
                user.setRole(rs.getString("role"));
                return user;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    public boolean updateUserProfile(User user) {
        String sql = "UPDATE users SET username = ?, email = ?, phone = ?, address = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPhone());
            ps.setString(4, user.getAddress());
            ps.setInt(5, user.getId());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}