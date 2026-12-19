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

@WebServlet("/removeFromCart")
public class RemoveFromCartServlet extends HttpServlet {
    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String productIdStr = request.getParameter("id");
        HttpSession session = request.getSession();
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        ProductDAO dao = new ProductDAO();

        if (cart != null && productIdStr != null) {
            int productId = Integer.parseInt(productIdStr);

            // Find the item to get its quantity before removing
            for (int i = 0; i < cart.size(); i++) {
                CartItem item = cart.get(i);
                if (item.getProduct().getId() == productId) {
                    int quantityToReturn = item.getQuantity();

                    // Restore the stock in the database
                    dao.updateStock(productId, quantityToReturn);

                    // Remove from the session cart
                    cart.remove(i);
                    break;
                }
            }
            session.setAttribute("cart", cart);
        }
        response.sendRedirect("cart.jsp");
    }
}