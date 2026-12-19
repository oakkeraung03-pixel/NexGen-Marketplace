package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
// Map, HashMap, List, ArrayList တို့အတွက်
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.dao.ProductDAO;
import com.nexgen.model.CartItem;
import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/CheckoutServlet")
public class CheckoutServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");

        if (userId == null) { response.sendRedirect("login.jsp"); return; }
        if (cart == null || cart.isEmpty()) { response.sendRedirect("cart.jsp?error=empty_cart"); return; }

        String address = request.getParameter("shippingAddress");
        String phone = request.getParameter("phoneNumber");

        double totalAmount = 0;
        for (CartItem item : cart) { totalAmount += item.getProduct().getPrice() * item.getQuantity(); }

        ProductDAO dao = new ProductDAO();

        try {
            double balance = dao.getWalletBalance(userId);
            if (balance < totalAmount) {
                response.sendRedirect("cart.jsp?error=insufficient_funds");
                return;
            }

            try (Connection con = DBConnection.getConnection()) {
                String custSql = "INSERT INTO Customers (customer_id, shipping_address, phone_number) VALUES (?, ?, ?) " +
                                 "ON DUPLICATE KEY UPDATE shipping_address=?, phone_number=?";
                try (PreparedStatement ps = con.prepareStatement(custSql)) {
                    ps.setInt(1, userId); ps.setString(2, address); ps.setString(3, phone);
                    ps.setString(4, address); ps.setString(5, phone);
                    ps.executeUpdate();
                }
            }

            // Wallet ငွေဖြတ်ခြင်း
            dao.updateWalletBalance(userId, -totalAmount);

            // ၁။ Cart ထဲက ပစ္စည်းတွေကို ဆိုင် (SellerId) အလိုက် Group ခွဲပါ
            Map<Integer, List<CartItem>> itemsBySeller = new HashMap<>();
            for (CartItem item : cart) {
                int sId = (item.getSellerId() > 0) ? item.getSellerId() : item.getProduct().getSellerId();
                item.setSellerId(sId);
                itemsBySeller.computeIfAbsent(sId, k -> new ArrayList<>()).add(item);
            }

            // ၂။ ဆိုင်တစ်ဆိုင်ချင်းစီအတွက် Order အသစ်စီ ဖန်တီးပါ
            boolean allOrdersCreated = true;
            for (Map.Entry<Integer, List<CartItem>> entry : itemsBySeller.entrySet()) {
                List<CartItem> sellerItems = entry.getValue();
                double sellerTotal = 0;
                for (CartItem item : sellerItems) { sellerTotal += item.getProduct().getPrice() * item.getQuantity(); }

                // ဆိုင်အလိုက် Order ခွဲ၍ Create လုပ်ခြင်း
                boolean created = dao.createOrder(userId, sellerTotal, "Held_by_Admin", "Pending", "Pending_Shipping", "Held_Payment", sellerItems);

                if (!created) {
                    allOrdersCreated = false;
                    break;
                }
            }

            if (allOrdersCreated) {
                session.removeAttribute("cart");
                response.sendRedirect("orders.jsp?success=checkout_complete");
            } else {
                dao.updateWalletBalance(userId, totalAmount);
                response.sendRedirect("cart.jsp?error=order_failed");
            }

        } catch (Exception e) {
            e.printStackTrace();
            // Error တက်ပါက Wallet ပြန်ဖြည့်ပေးရန်
            try { dao.updateWalletBalance(userId, totalAmount); } catch(Exception ex) { ex.printStackTrace(); }
            response.sendRedirect("cart.jsp?error=server_error");
        }
    }
}