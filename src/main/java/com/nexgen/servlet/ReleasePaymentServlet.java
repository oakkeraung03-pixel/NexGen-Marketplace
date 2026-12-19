package com.nexgen.servlet;

import java.io.IOException;

import com.dao.escrowDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/ReleasePaymentServlet")
public class ReleasePaymentServlet extends HttpServlet {
    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String orderIdStr = request.getParameter("orderId");
        if (orderIdStr == null) {
            System.out.println("DEBUG: orderId parameter is missing!");
            return;
        }

        int orderId = Integer.parseInt(orderIdStr);
        escrowDAO dao = new escrowDAO();

        try {
            boolean success = dao.releasePayment(orderId);
            if (success) {
                response.sendRedirect("escrow_management.jsp?msg=success");
            } else {
                System.out.println("DEBUG: releasePayment() returned false for orderId: " + orderId);
                response.sendRedirect("escrow_management.jsp?error=payment_failed");
            }
        } catch (Exception e) {
            // အရေးကြီးဆုံး: ဒီနေရာမှာ Error အမှန်တကယ်ပေါ်လာမယ်
            System.err.println("CRITICAL ERROR in ReleasePaymentServlet:");
            e.printStackTrace();
            response.sendRedirect("escrow_management.jsp?error=exception_thrown");
        }
    }
}