package com.nexgen.servlet;

import java.io.IOException;
import java.util.List;

import com.dao.ProductDAO;
import com.nexgen.model.CartItem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/updateCart")
public class UpdateCartServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String productIdStr = request.getParameter("productId");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        ProductDAO dao = new ProductDAO();

        if (cart != null && productIdStr != null && action != null) {
            int productId = Integer.parseInt(productIdStr);

            for (CartItem item : cart) {
                if (item.getProduct().getId() == productId) {
                    if ("increase".equals(action)) {
                        // Stock စစ်ဆေးခြင်း
                        int currentStock = dao.getProductStock(productId);
                        if (currentStock > 0) {
                            // Cart မှာ တိုးရင် Database ထဲက Stock ကို 1 နှုတ်မယ်
                            item.setQuantity(item.getQuantity() + 1);
                            dao.updateStock(productId, -1);
                        } else {
                            response.sendRedirect("cart.jsp?error=insufficient_stock&name=" + item.getProduct().getName());
                            return;
                        }
                    }
                    else if ("decrease".equals(action)) {
                        if (item.getQuantity() > 1) {
                            // Cart မှာ လျော့ရင် Database ထဲက Stock ကို 1 ပြန်ပေါင်းမယ်
                            item.setQuantity(item.getQuantity() - 1);
                            dao.updateStock(productId, 1);
                        }
                    }
                    break;
                }
            }
            session.setAttribute("cart", cart);
        }
        response.sendRedirect("cart.jsp");
    }
}