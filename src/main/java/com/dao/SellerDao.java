package com.dao;

import java.sql.Connection;
//import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.nexgen.model.Order;
import com.nexgen.util.DBConnection;

public class SellerDao {

	public Connection getConnection() {
	    return DBConnection.getConnection();
	}

    // 💡 အသစ်ထည့်ထားသော Method: Email မှတစ်ဆင့် User ID ရှာရန်
    public int getUserIdByEmail(String email) {
        String sql = "SELECT user_id FROM users WHERE email = ?";
        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("user_id");
            }
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }

    public boolean registerseller(Seller seller) {
        String sql = "INSERT INTO users (username, email, password_hash, role,profile_image,status) VALUES (?, ?, ?,?, ?, 'Active')";
        try (Connection conn = getConnection(); PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, seller.getName());
            pstmt.setString(2, seller.getEmail());
            pstmt.setString(3, seller.getPassword());
            pstmt.setString(4, seller.getRole());
            pstmt.setString(5, seller.getProfile_image());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public boolean isEmailExists(String email) {
        String sql = "SELECT email FROM users WHERE email = ?";
        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public String loginValidate(String email, String password) {
        String sql = "SELECT role FROM users WHERE email=? AND password_hash=?";
        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getString("role");
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }
    public List<Order> getOrdersBySellerId(int sellerId) {
        List<Order> list = new ArrayList<>();
        // Order_Items နှင့် Products ကို Join လုပ်ပြီး Seller ID နဲ့ စစ်ထုတ်ခြင်း
        String sql = "SELECT DISTINCT o.* FROM Orders o " +
                     "JOIN Order_Items oi ON o.order_id = oi.order_id " +
                     "JOIN Products p ON oi.product_id = p.product_id " +
                     "WHERE p.seller_id = ? ORDER BY o.order_id DESC";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, sellerId);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                Order o = new Order();
                o.setOrderId(rs.getInt("order_id"));
                o.setTotalAmount(rs.getDouble("total_amount"));
                o.setEscrowStatus(rs.getString("escrow_status"));
                o.setOrderStatus(rs.getString("order_status"));
                o.setShippingInfoStatus(rs.getString("shipping_info_status"));
                o.setPaymentStatus(rs.getString("payment_status"));
                list.add(o);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
    public String getStatusByEmail(String email) {
        String status = "Active"; // default
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT status FROM Users WHERE email = ?")) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                status = rs.getString("status");
            }
        } catch (Exception e) { e.printStackTrace(); }
        return status;
    }

 // Monthly Sales Data အတွက်
    public String getMonthlySalesJson(String email) {
        List<Double> salesList = new ArrayList<>();
        for (int i = 0; i < 12; i++) salesList.add(0.0);

        String sql = "SELECT MONTH(o.created_at) AS m, SUM(oi.quantity * oi.unit_price) AS total " +
                     "FROM orders o JOIN order_items oi ON o.order_id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.product_id " +
                     "JOIN users u ON p.seller_id = u.user_id " +
                     "WHERE u.email = ? AND YEAR(o.created_at) = YEAR(CURDATE()) " +
                     "GROUP BY MONTH(o.created_at)";

        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int m = rs.getInt("m") - 1;
                if (m >= 0 && m < 12) salesList.set(m, rs.getDouble("total"));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return salesList.toString();
    }

    // Product Stock Data အတွက် (Pie Chart)
    public String getProductStockJson(String email) {
        // ဥပမာ: [['Laptop', 5], ['Mouse', 20]] ပုံစံမျိုးထုတ်ပေးပါမယ်
        StringBuilder json = new StringBuilder("[");
        String sql = "SELECT p.name, p.stock_quantity FROM products p " +
                     "JOIN users u ON p.seller_id = u.user_id WHERE u.email = ?";

        try (Connection conn = getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                json.append("['").append(rs.getString("name")).append("', ")
                    .append(rs.getInt("stock_quantity")).append("],");
            }
            if (json.length() > 1) json.setLength(json.length() - 1); // နောက်ဆုံး comma ဖြုတ်
        } catch (Exception e) { e.printStackTrace(); }
        return json.append("]").toString();
    }
}