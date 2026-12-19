package com.nexgen.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import com.dao.ProductDAO;
import com.nexgen.model.CartItem;
import com.nexgen.model.Product;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/addToCart")
public class AddToCartServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
    	HttpSession session = request.getSession(false);

    	if (session == null) {
    	    response.sendRedirect("login.jsp");
    	    return;
    	}

    	String role = (String) session.getAttribute("userRole");

    	if (role != null && role.equalsIgnoreCase("Seller")) {
    	    response.sendRedirect("home.jsp?error=seller_cannot_buy");
    	    return;
    	}

        String productIdStr = request.getParameter("id");
        if (productIdStr != null && !productIdStr.isEmpty()) {
            int productId = Integer.parseInt(productIdStr);
            ProductDAO dao = new ProductDAO();
            Product product = dao.getProductById(productId);

            if (product != null) {

                List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
                if (cart == null) cart = new ArrayList<>();

                // 🎯 STOCK VALIDATION: Cart ထဲ မထည့်ခင် Stock လောက်မလောက် အရင်စစ်မယ်
                int currentStock = dao.getProductStock(productId);
                int inCartQty = 0;

                for (CartItem item : cart) {
                    if (item.getProduct().getId() == productId) {
                        inCartQty = item.getQuantity();
                        break;
                    }
                }

                // လက်ရှိ Stock က Cart ထဲမှာရှိတာထက် ပိုမှသာ ထည့်ခိုင်းမယ်
                if (currentStock > inCartQty) {
                    boolean isExist = false;
                    for (CartItem item : cart) {
                        if (item.getProduct().getId() == productId) {
                            item.setQuantity(item.getQuantity() + 1);
                            isExist = true;
                            break;
                        }
                    }

                    if (!isExist) {
                        CartItem newItem = new CartItem();
                        newItem.setProduct(product);
                        newItem.setQuantity(1);
                        cart.add(newItem);
                    }
                    dao.updateStock(productId, -1);
                    session.setAttribute("cart", cart);
                } else {
                    // Stock မလောက်ရင် home.jsp ကို error message နဲ့ ပြန်ပို့နိုင်ပါတယ်
                    response.sendRedirect("home.jsp?error=out_of_stock");
                    return;
                }
            }
        }
        response.sendRedirect("home.jsp");
    }
}