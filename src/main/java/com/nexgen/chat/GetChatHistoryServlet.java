package com.nexgen.chat;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

import com.google.gson.Gson;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/getChatHistory")
public class GetChatHistoryServlet extends HttpServlet {
    private MessageDAO messageDAO = new MessageDAO();
    private Gson gson = new Gson();

    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");

        String adminEmail = request.getParameter("adminEmail");
        String sellerEmail = request.getParameter("sellerEmail");

        PrintWriter out = response.getWriter();

        if (adminEmail != null && sellerEmail != null) {
            List<MessageDTO> history = messageDAO.getChatHistory(adminEmail, sellerEmail);
            out.print(gson.toJson(history));
        } else {
            out.print("[]");
        }
        out.flush();
    }
}