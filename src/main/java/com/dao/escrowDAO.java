package com.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import com.nexgen.util.DBConnection;

import com.nexgen.model.Order;

public class escrowDAO {

	private Connection getConnection() throws SQLException {
	    return DBConnection.getConnection();
	}
	
    public List<Order> getPendingEscrowOrders() {
        List<Order> list = new ArrayList<>();
        // အခု columns အသစ် ၂ ခုပါ ထည့်ဆွဲမယ်
        String sql =
        		"SELECT order_id, customer_id, total_amount, escrow_status, order_status, shipping_info_status, payment_status " +
        		"FROM Orders " +
        		"WHERE escrow_status IN ('Held_by_Admin','Released_to_Seller')";

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Order o = new Order();
                o.setOrderId(rs.getInt("order_id"));
                o.setCustomerId(rs.getInt("customer_id"));
                o.setTotalAmount(rs.getDouble("total_amount"));
                o.setEscrowStatus(rs.getString("escrow_status"));
                o.setOrderStatus(rs.getString("order_status"));
                o.setShippingInfoStatus(rs.getString("shipping_info_status"));
                o.setPaymentStatus(rs.getString("payment_status"));
                o.setOrderStatus(rs.getString("order_status"));

                list.add(o);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
        }

    public boolean releasePayment(int orderId) {
    	String updateOrderSql =
    			"UPDATE Orders SET " +
    			"payment_status = 'Released', " +
    			"escrow_status = 'Released_to_Seller', " +
    			"order_status = 'Finished_Order' " +
    			"WHERE order_id = ?";
        String getOrderDetailsSql = "SELECT o.total_amount, oi.product_id FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id WHERE o.order_id = ?";
        String getSellerSql = "SELECT seller_id FROM products WHERE product_id = ?";
        String updateWalletSql = "UPDATE Wallets SET balance = balance + ? WHERE user_id = ?";

        Connection conn = null;
        try {
            conn = getConnection();
            conn.setAutoCommit(false); // Transaction စတင်

            // ၁။ Order Details ရယူရန်
            PreparedStatement ps1 = conn.prepareStatement(getOrderDetailsSql);
            ps1.setInt(1, orderId);
            ResultSet rs1 = ps1.executeQuery();

            if (rs1.next()) {
                double amount = rs1.getDouble("total_amount");
                int productId = rs1.getInt("product_id");

                // ၂။ Seller ID ရှာရန်
                PreparedStatement ps2 = conn.prepareStatement(getSellerSql);
                ps2.setInt(1, productId);
                ResultSet rs2 = ps2.executeQuery();

                if (rs2.next()) {
                    int sellerId = rs2.getInt("seller_id");

                    // ===== DEBUG =====
                    System.out.println("Order ID = " + orderId);
                    System.out.println("Amount = " + amount);
                    System.out.println("Product ID = " + productId);
                    System.out.println("Seller ID = " + sellerId);

                    // ၃။ Wallet Balance Update
                    PreparedStatement ps3 = conn.prepareStatement(updateWalletSql);
                    ps3.setDouble(1, amount);
                    ps3.setInt(2, sellerId);

                    int walletUpdated = ps3.executeUpdate();

                    System.out.println("Wallet Updated = " + walletUpdated);

                    if (walletUpdated == 0) {
                        System.out.println("Wallet update failed!");
                        conn.rollback();
                        return false;
                    }

                    // ၄။ Order Status Update
                    PreparedStatement ps4 = conn.prepareStatement(updateOrderSql);
                    ps4.setInt(1, orderId);

                    int orderUpdated = ps4.executeUpdate();

                    System.out.println("Order Updated = " + orderUpdated);

                    if (orderUpdated == 0) {
                        conn.rollback();
                        return false;
                    }

                    conn.commit();
                    return true;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        } finally {
            try { if (conn != null) conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
        return false;
    }

    }
