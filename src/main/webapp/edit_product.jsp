<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>
<%
    String productId = request.getParameter("id");
    String name = "", description = "";
    double price = 0.0;
    int stock = 0;

    // Product အချက်အလက်များကို Database မှ ဆွဲထုတ်ခြင်း
    try (Connection con = DBConnection.getConnection()) {
        String sql = "SELECT * FROM products WHERE product_id = ?";
        PreparedStatement pst = con.prepareStatement(sql);
        pst.setString(1, productId);
        ResultSet rs = pst.executeQuery();
        if (rs.next()) {
            name = rs.getString("name");
            price = rs.getDouble("price");
            stock = rs.getInt("stock_quantity");
            description = rs.getString("description");
        }
    } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Product</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-900 text-white p-10">
    <div class="max-w-2xl mx-auto bg-slate-800 p-8 rounded-2xl">
        <h2 class="text-2xl font-bold mb-6">Edit Product</h2>
        <form action="UpdateProductServlet" method="POST">
            <input type="hidden" name="productId" value="<%= productId %>">
            
            <div class="mb-4">
                <label>Product Name</label>
                <input type="text" name="name" value="<%= name %>" class="w-full p-3 bg-slate-900 border border-slate-700 rounded-xl" required>
            </div>
            
            <div class="grid grid-cols-2 gap-4 mb-4">
                <div>
                    <label>Price (MMK)</label>
                    <input type="number" name="price" value="<%= price %>" class="w-full p-3 bg-slate-900 border border-slate-700 rounded-xl" required>
                </div>
                <div>
                    <label>Stock</label>
                    <input type="number" name="stock" value="<%= stock %>" class="w-full p-3 bg-slate-900 border border-slate-700 rounded-xl" required>
                </div>
            </div>
            
            <div class="mb-6">
                <label>Description</label>
                <textarea name="description" class="w-full p-3 bg-slate-900 border border-slate-700 rounded-xl"><%= description %></textarea>
            </div>
            
            <button type="submit" class="w-full bg-blue-600 py-3 rounded-xl font-bold hover:bg-blue-700">Update Product</button>
            <a href="seller_dashboard.jsp" class="block text-center mt-4 text-slate-400 hover:text-white">Cancel</a>
        </form>
    </div>
</body>
</html>