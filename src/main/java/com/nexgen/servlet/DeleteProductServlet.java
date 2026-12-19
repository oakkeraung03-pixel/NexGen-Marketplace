package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/DeleteProductServlet")
public class DeleteProductServlet extends HttpServlet {

    // 1. GET method ကို ထပ်ထည့်ပေးလိုက်ပါ
    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }

    // 2. POST method ကိုလည်း ဒီကိုပဲ လွှဲပေးပါ
    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        processRequest(request, response);
    }

    // 3. Logic အားလုံးကို ဒီ Method တစ်ခုတည်းမှာ စုရေးလိုက်ပါ
    private void processRequest(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String productId = request.getParameter("productId");
        String errorMessage = null;

        if (productId != null) {
            try (Connection con = DBConnection.getConnection()) {
                String sql = "DELETE FROM products WHERE product_id = ?";
                try (PreparedStatement pst = con.prepareStatement(sql)) {
                    pst.setString(1, productId);
                    pst.executeUpdate();
                }
            } catch (java.sql.SQLIntegrityConstraintViolationException e) {
                errorMessage = "ဒီပစ္စည်းက အော်ဒါတင်ထားပြီးသားဖြစ်တဲ့အတွက် ဖျက်လို့မရပါဘူး။";
            } catch (Exception e) {
                errorMessage = "တစ်ခုခုမှားယွင်းနေပါတယ်။ နောက်မှပြန်ကြိုးစားပါ။";
                e.printStackTrace();
            }
        }

        if (errorMessage != null) {
            request.getSession().setAttribute("deleteError", errorMessage);
        }

        response.sendRedirect("seller_dashboard.jsp");
    }
}