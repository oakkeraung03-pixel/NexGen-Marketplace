package com.nexgen.controller;

import java.io.IOException;

import com.dao.SellerDao;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/sellerDashboard")
public class SellerDashboardServlet extends HttpServlet {
    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String sellerEmail = (String) session.getAttribute("userEmail");

        if (sellerEmail == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        SellerDao dao = new SellerDao();
        // Data တွေကို Session ထဲ ထည့်ပေးလိုက်တယ်
        session.setAttribute("monthlySalesData", dao.getMonthlySalesJson(sellerEmail));
        session.setAttribute("stockData", dao.getProductStockJson(sellerEmail));

        request.getRequestDispatcher("seller_dashboard.jsp").forward(request, response);
    }
}