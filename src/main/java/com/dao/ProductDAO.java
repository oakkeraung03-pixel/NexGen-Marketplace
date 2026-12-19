package com.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
//import java.util.Locale.Category;

import com.nexgen.model.CartItem;
import com.nexgen.model.Category;
import com.nexgen.model.Order;
import com.nexgen.model.Product;
import com.nexgen.util.DBConnection;

public class ProductDAO {

	private String sellerName; // ဒီ field အသစ် ထည့်ပါ

	public String getSellerName() { return sellerName; }
	public void setSellerName(String sellerName) { this.sellerName = sellerName; }

    // --- PRODUCT METHODS ---

//	public List<Product> getAllProducts() {
//	    List<Product> list = new ArrayList<>();
//	    // SQL Query မှာ p.* ပါရင် description ပါရမယ်၊ ဒါပေမဲ့ သေချာအောင် p.description ကို ထည့်ခေါ်မယ်
//	    String sql = "SELECT p.*, u.username as seller_name FROM Products p " +
//	                 "LEFT JOIN Users u ON p.seller_id = u.user_id ORDER BY p.product_id DESC";
//
//	    try (Connection conn = DBConnection.getConnection();
//	         PreparedStatement ps = conn.prepareStatement(sql);
//	         ResultSet rs = ps.executeQuery()) {
//	        while (rs.next()) {
//	            Product p = new Product();
//	            p.setId(rs.getInt("product_id"));
//	            p.setName(rs.getString("name"));
//	            p.setPrice(rs.getDouble("price"));
//	            p.setImageUrl(rs.getString("image_url"));
//	            p.setStockQuantity(rs.getInt("stock_quantity"));
//
//	            // 🛑 ဒီမှာ Description ကို သေချာ assign လုပ်ပါ
//	            p.setDescription(rs.getString("description"));
//
//	            p.setSellerName(rs.getString("seller_name"));
//	            list.add(p);
//	        }
//	    } catch (Exception e) { e.printStackTrace(); }
//	    return list;
//	}

    public Product getProductById(int id) {
        Product p = null;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM products WHERE product_id = ?")) {
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                p = new Product();
                p.setId(rs.getInt("product_id"));
                p.setName(rs.getString("name"));
                p.setPrice(rs.getDouble("price"));
                p.setImageUrl(rs.getString("image_url"));
                p.setDescription(rs.getString("description"));
                p.setCategoryId(rs.getInt("category_id"));
                p.setSellerId(rs.getInt("seller_id"));
                p.setStockQuantity(rs.getInt("stock_quantity"));
            }
        } catch (Exception e) { e.printStackTrace(); }
        return p;
    }

    public List<Product> getProductsByCategoryId(int categoryId) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE category_id = ? ORDER BY product_id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, categoryId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Product p = new Product();
                p.setId(rs.getInt("product_id"));
                p.setName(rs.getString("name"));
                p.setPrice(rs.getDouble("price"));
                p.setImageUrl(rs.getString("image_url"));
                p.setCategoryId(rs.getInt("category_id"));
                p.setDescription(rs.getString("description"));
                p.setSellerId(rs.getInt("seller_id"));
                p.setStockQuantity(rs.getInt("stock_quantity"));
                list.add(p);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean addProduct(Product product) {
        String sql = "INSERT INTO products (name, price, category_id, seller_id, image_url, description, stock_quantity) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, product.getName());
            ps.setDouble(2, product.getPrice());
            ps.setInt(3, product.getCategoryId());
            ps.setInt(4, product.getSellerId());
            ps.setString(5, product.getImageUrl());
            ps.setString(6, product.getDescription());
            ps.setInt(7, product.getStockQuantity());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) { e.printStackTrace(); return false; }
    }

    public void updateStock(int productId, int change) {
        String sql = "UPDATE products SET stock_quantity = stock_quantity + ? WHERE product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, change);
            ps.setInt(2, productId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    // --- ESCROW & WALLET METHODS ---

    public double getWalletBalance(int userId) {
        String sql = "SELECT balance FROM Wallets WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getDouble("balance");
        } catch (Exception e) { e.printStackTrace(); }
        return 0.0;
    }

    public void updateWalletBalance(int userId, double amount) {
        String sql = "UPDATE Wallets SET balance = balance + ? WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, amount);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    // --- UPDATED createOrder method ---
 // --- UPDATED createOrder method ---
    public boolean createOrder(int userId, double totalAmount, String escrowStatus, String orderStatus, String shipStatus, String paymentStatus, List<CartItem> cart) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Transaction စတင်

            // ၁။ Orders table ကို insert လုပ်
            String orderSql = "INSERT INTO Orders (customer_id, total_amount, escrow_status, order_status, shipping_info_status, payment_status) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement psOrder = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS);
            psOrder.setInt(1, userId);
            psOrder.setDouble(2, totalAmount);
            psOrder.setString(3, escrowStatus);
            psOrder.setString(4, orderStatus);
            psOrder.setString(5, shipStatus);
            psOrder.setString(6, paymentStatus);
            psOrder.executeUpdate();

            // ID အသစ်ပြန်ယူ
            ResultSet rs = psOrder.getGeneratedKeys();
            int orderId = 0;
            if (rs.next()) orderId = rs.getInt(1);

            // ၂။ Order_Items table ထဲကို ပစ္စည်းတွေ ထည့်မယ်
         // ProductDAO.java တွင် ပြင်ဆင်ရန်
         // ၂။ Order_Items table ထဲကို ပစ္စည်းတွေ ထည့်မယ်
         // SQL query တွင် seller_id ကို ထည့်လိုက်ပါ
         String itemSql = "INSERT INTO Order_Items (order_id, product_id, quantity, unit_price, seller_id) VALUES (?, ?, ?, ?, ?)";
         PreparedStatement psItem = conn.prepareStatement(itemSql);
         for (CartItem item : cart) {
             psItem.setInt(1, orderId);
             psItem.setInt(2, item.getProductId());
             psItem.setInt(3, item.getQuantity());
             psItem.setDouble(4, item.getPrice());

             // seller_id ကို ထည့်ပေးပါ
             psItem.setInt(5, item.getSellerId());
             psItem.executeUpdate();
         }

            conn.commit();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            try { if(conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            return false;
        } finally {
            try { if(conn != null) conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
    }

    public List<Order> getOrdersByUserId(int userId) {
        List<Order> list = new ArrayList<>();

        // SQL ပြင်ဆင်ချက်: shop_name ကို sellers table ထဲကနေ ဆွဲထုတ်ပါမယ်
        // ဒီနေရာမှာ orders table ရဲ့ seller_id ကို အခြေခံပြီး shop_name ကို ယူတာပါ
     String sql = "SELECT o.*, p.name as product_name, oi.unit_price, oi.quantity, oi.seller_id, " +
             "(SELECT shop_name FROM contract_requests WHERE user_id = oi.seller_id) as shop_name " +
             "FROM Orders o " +
             "LEFT JOIN Order_Items oi ON o.order_id = oi.order_id " +
             "LEFT JOIN Products p ON oi.product_id = p.product_id " +
             "WHERE o.customer_id = ? ORDER BY o.order_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();

            while(rs.next()) {
                Order o = new Order();
                o.setOrderId(rs.getInt("order_id"));
                o.setSellerId(rs.getInt("seller_id"));

                // shop_name ရရှိပုံကို သေချာအောင် စစ်ဆေးပေးပါ
                o.setShopName(rs.getString("shop_name"));

                o.setProductName(rs.getString("product_name"));
                o.setQuantity(rs.getInt("quantity")); // 🛑 Order model တွင် setQuantity ရှိရမည်
                o.setTotalAmount(rs.getDouble("unit_price") * rs.getInt("quantity")); // 🛑 ဤသို့ပြင်ပါ
                o.setOrderStatus(rs.getString("order_status"));
                o.setShippingInfoStatus(rs.getString("shipping_info_status"));
                o.setEscrowStatus(rs.getString("escrow_status"));

                list.add(o);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public void updateOrderStatus(int orderId, String status) {
        String sql = "UPDATE Orders SET order_status = ? WHERE order_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        } catch (Exception e) { e.printStackTrace(); }
    }

    public List<Product> searchProducts(String keyword) {
        List<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE name LIKE ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, "%" + keyword + "%");
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Product p = new Product();
                p.setId(rs.getInt("product_id"));
                p.setName(rs.getString("name"));
                p.setPrice(rs.getDouble("price"));
                p.setImageUrl(rs.getString("image_url"));
                list.add(p);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
 // ProductDAO.java ထဲတွင် ဤသို့ရှိရမည်
 // ProductDAO.java ထဲမှာ ဒီပုံစံဖြစ်ရပါမယ်
    public int getProductStock(int productId) {
        int stock = 0;
        try (Connection con = DBConnection.getConnection()) {
            // သင့် table နာမည်နဲ့ column နာမည် (stock, id) တွေ မှန်ရဲ့လားပြန်စစ်ပါ
            String sql = "SELECT stock_quantity FROM Products WHERE product_id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, productId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                stock = rs.getInt("stock_quantity");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return stock;
        }
    public List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT * FROM Categories"; // မင်းရဲ့ table name နဲ့ တိုက်စစ်ပါ
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Category c = new Category();
                c.setId(rs.getInt("category_id"));
                c.setName(rs.getString("category_name"));
                list.add(c);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
 // ProductDAO.java
    public List<Product> getAllProducts() {
        List<Product> list = new ArrayList<>();

        // SQL ပြင်ဆင်ချက်: Users table အစား shop_name ပါတဲ့ table ကို Join ပါ
        // အစ်ကို့ database schema အရ contract_requests table မှာ shop_name ရှိတယ်ဆိုရင်:
        String sql = "SELECT p.*, cr.shop_name FROM Products p " +
                     "LEFT JOIN contract_requests cr ON p.seller_id = cr.user_id " +
                     "ORDER BY p.product_id DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Product p = new Product();
                p.setId(rs.getInt("product_id"));
                p.setName(rs.getString("name"));
                p.setPrice(rs.getDouble("price"));
                p.setImageUrl(rs.getString("image_url"));
                p.setStockQuantity(rs.getInt("stock_quantity"));
                p.setDescription(rs.getString("description"));
                p.setCategoryId(rs.getInt("category_id"));

                // shop_name ကို ထည့်ပေးခြင်း
                p.setShopName(rs.getString("shop_name"));

                list.add(p);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }
    public boolean updateOrderStatusBySeller(int orderId,
            int sellerId,
            String status) {

String sql =
"UPDATE Orders " +
"SET order_status = ?, payment_status='Held_Payment' " +
"WHERE order_id = ?";

try(Connection con = DBConnection.getConnection();
PreparedStatement pst = con.prepareStatement(sql)) {

pst.setString(1, status);
pst.setInt(2, orderId);

return pst.executeUpdate() > 0;

} catch(Exception e) {
e.printStackTrace();
return false;
}
}
    }
