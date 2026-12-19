<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>
<div class="space-y-6">
    <div class="flex justify-between items-center">
        <h2 class="text-xl font-bold text-white">Your Products</h2>
    </div>
    <%-- Error Message ပြသသည့်နေရာ (Table အပေါ်မှာ ထည့်ပါ) --%>
<%
    String deleteError = (String) session.getAttribute("deleteError");
    if (deleteError != null) {
%>
    <div class="bg-red-500/20 border border-red-500 text-red-200 p-4 rounded-xl mb-6">
        <i class="fa-solid fa-circle-exclamation"></i> <%= deleteError %>
    </div>
<% 
        session.removeAttribute("deleteError"); // ပြပြီးတာနဲ့ ဖျက်ပစ်မယ်
    }
%>
    <div class="bg-[#0f131e] rounded-2xl border border-white/10 overflow-hidden">
        <table class="w-full text-left text-slate-300">
            <thead class="bg-white/5 border-b border-white/10">
                <tr>
                    <th class="p-4">Product Name</th>
                    <th class="p-4">Price (MMK)</th>
                    <th class="p-4">Stock</th>
                    <th class="p-4 text-center">Actions</th>
                </tr>
            </thead>
            <tbody>
            <%
                Integer sellerId = (Integer) session.getAttribute("userId");
                try (Connection con = DBConnection.getConnection()) {
                    String sql = "SELECT * FROM products WHERE seller_id = ?";
                    PreparedStatement pst = con.prepareStatement(sql);
                    pst.setInt(1, sellerId);
                    ResultSet rs = pst.executeQuery();
                    while(rs.next()) {
                        int pId = rs.getInt("product_id");
            %>
                <tr class="border-b border-white/5 hover:bg-white/5 transition-colors">
                    <td class="p-4 text-white"><%= rs.getString("name") %></td>
                    <td class="p-4"><%= rs.getBigDecimal("price") %></td>
                    <td class="p-4"><%= rs.getInt("stock_quantity") %></td>
                    <td class="p-4 flex justify-center gap-4">
                        <button onclick="openEditModal(<%= pId %>, '<%= rs.getString("name") %>', <%= rs.getBigDecimal("price") %>, <%= rs.getInt("stock_quantity") %>)" 
                                class="text-blue-400 hover:text-blue-300 transition-all">
                            <i class="fa-solid fa-pen-to-square"></i>
                        </button>
                        <a href="DeleteProductServlet?productId=<%= pId %>" 
                           onclick="return confirm('Delete this product?')"
                           class="text-red-400 hover:text-red-300 transition-all">
                            <i class="fa-solid fa-trash"></i>
                        </a>
                    </td>
                </tr>
            <% } } catch(Exception e) { e.printStackTrace(); } %>
            </tbody>
        </table>
    </div>
</div>

<div id="editModal" class="fixed inset-0 bg-black/70 backdrop-blur-sm hidden flex items-center justify-center z-[100]">
    <div class="bg-[#1e293b] p-8 rounded-3xl w-96 border border-white/10 shadow-2xl">
        <h3 class="text-xl font-bold text-white mb-6">Edit Product</h3>
        <form action="UpdateProductServlet" method="POST" class="space-y-4">
            <input type="hidden" id="editProductId" name="productId">
            <div>
                <label class="text-slate-400 text-sm">Product Name</label>
                <input type="text" id="editName" name="name" class="w-full mt-1 p-3 bg-[#0f131e] border border-white/10 rounded-xl text-white outline-none focus:border-blue-500">
            </div>
            <div>
                <label class="text-slate-400 text-sm">Price (MMK)</label>
                <input type="number" id="editPrice" name="price" class="w-full mt-1 p-3 bg-[#0f131e] border border-white/10 rounded-xl text-white outline-none focus:border-blue-500">
            </div>
            <div>
                <label class="text-slate-400 text-sm">Stock</label>
                <input type="number" id="editStock" name="stock" class="w-full mt-1 p-3 bg-[#0f131e] border border-white/10 rounded-xl text-white outline-none focus:border-blue-500">
            </div>
            <div class="flex gap-3 pt-4">
                <button type="button" onclick="closeModal()" class="flex-1 p-3 rounded-xl bg-slate-700 hover:bg-slate-600 text-white font-bold">Cancel</button>
                <button type="submit" class="flex-1 p-3 rounded-xl bg-blue-600 hover:bg-blue-500 text-white font-bold">Update</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openEditModal(id, name, price, stock) {
        document.getElementById('editProductId').value = id;
        document.getElementById('editName').value = name;
        document.getElementById('editPrice').value = price;
        document.getElementById('editStock').value = stock;
        document.getElementById('editModal').classList.remove('hidden');
    }
    function closeModal() {
        document.getElementById('editModal').classList.add('hidden');
    }
</script>