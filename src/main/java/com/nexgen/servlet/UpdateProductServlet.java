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

@WebServlet("/UpdateProductServlet")
public class UpdateProductServlet extends HttpServlet {
	// UpdateProductServlet.java
	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
	    int id = Integer.parseInt(request.getParameter("productId"));
	    String name = request.getParameter("name");
	    double price = Double.parseDouble(request.getParameter("price"));
	    int stock = Integer.parseInt(request.getParameter("stock"));

	    try (Connection con = DBConnection.getConnection()) {
	        String sql = "UPDATE products SET name = ?, price = ?, stock_quantity = ? WHERE product_id = ?";
	        PreparedStatement pst = con.prepareStatement(sql);
	        pst.setString(1, name);
	        pst.setDouble(2, price);
	        pst.setInt(3, stock);
	        pst.setInt(4, id);
	        pst.executeUpdate();
	    } catch(Exception e) { e.printStackTrace(); }

	    response.sendRedirect("seller_dashboard.jsp"); // Dashboard ကို ပြန်ပို့ခြင်း
	}
}