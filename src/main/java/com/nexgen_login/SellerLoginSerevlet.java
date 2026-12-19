package com.nexgen_login;

import java.io.IOException;

import com.dao.SellerDao;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/SellerLogin")
public class SellerLoginSerevlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        HttpSession session = request.getSession();

        // 1. Lock စစ်ဆေးခြင်း (30 seconds)
        Long lockTime = (Long) session.getAttribute("lockTime");
        if (lockTime != null) {
            long timeLeft = (System.currentTimeMillis() - lockTime) / 1000;
            if (timeLeft < 30) {
                response.sendRedirect("login.jsp?error=wait");
                return;
            } else {
                session.removeAttribute("lockTime"); // 30 seconds ကျော်သွားရင် Lock ဖြုတ်မယ်
                session.removeAttribute("attempts");
            }
        }

        SellerDao dao = new SellerDao();
        String userRole = dao.loginValidate(email, password);

        if (userRole != null) {
            // Login အောင်မြင်ပါက attempts ကို ဖျက်ပစ်ပါ
            session.removeAttribute("attempts");

            String status = dao.getStatusByEmail(email);
            if ("Suspended".equalsIgnoreCase(status)) {
                response.sendRedirect("login.jsp?error=suspended");
                return;
            }

            int userId = dao.getUserIdByEmail(email);
            session.setAttribute("userEmail", email);
            session.setAttribute("userRole", userRole);
            session.setAttribute("userId", userId);

            // ... ကျန်တဲ့ Redirect logic များ (မူလအတိုင်း) ...
            if (userRole.equalsIgnoreCase("admin")) {
                session.setAttribute("adminId", userId);
                response.sendRedirect("admin.jsp");
            } else if (userRole.equalsIgnoreCase("seller")) {
                response.sendRedirect("seller_dashboard.jsp");
            } else {
                response.sendRedirect("home.jsp");
            }
        } else {
            // 2. Password မှားတိုင်း Counter တိုးခြင်း
            Integer attempts = (Integer) session.getAttribute("attempts");
            if (attempts == null) attempts = 0;
            attempts++;
            session.setAttribute("attempts", attempts);

            if (attempts >= 5) {
                session.setAttribute("lockTime", System.currentTimeMillis());
                response.sendRedirect("login.jsp?error=wait");
            } else {
                response.sendRedirect("login.jsp?error=invalid");
            }
        }
    }}