package com.nexgen.servlet;

import java.io.IOException;

import com.dao.ProductDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ApproveDeliveryServlet")
public class ApproveDeliveryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 1. JSP ကနေ ပို့လိုက်တဲ့ orderId နဲ့ sellerId ကို ဖမ်းယူခြင်း

        String orderIdStr = request.getParameter("orderId");
        String sellerIdStr = request.getParameter("sellerId");

        System.out.println("===== ApproveDeliveryServlet =====");
        System.out.println("orderId = " + orderIdStr);
        System.out.println("sellerId = " + sellerIdStr);


        if (orderIdStr != null && sellerIdStr != null) {
            try {

                int orderId = Integer.parseInt(orderIdStr);
                int sellerId = Integer.parseInt(sellerIdStr);

                ProductDAO dao = new ProductDAO();

                // 2. DAO method ကို orderId နဲ့ sellerId နှစ်ခုလုံး ပို့ပြီး Update လုပ်ခြင်း
                // အရေးကြီး: ဒီ Method အသစ်ကို DAO ထဲမှာ ရေးပေးရပါမယ်
                boolean success = dao.updateOrderStatusBySeller(orderId, sellerId, "Delivered");

                if (success) {
                    response.sendRedirect("orders.jsp?success=delivered");
                } else {
                    response.sendRedirect("orders.jsp?error=update_failed");
                }
            } catch (NumberFormatException e) {
                response.sendRedirect("orders.jsp?error=invalid_id");
            }
        } else {
            response.sendRedirect("orders.jsp?error=missing_parameters");
        }

    }

}