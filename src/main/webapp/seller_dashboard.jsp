<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection"%>
<%
    // မူရင်း Logic များ (Session Check)
    String sellerEmail = (String) session.getAttribute("userEmail");
    Integer userId = (Integer) session.getAttribute("userId");
    if (sellerEmail == null) { response.sendRedirect("login.jsp?error=Please login first."); return; }
    
    boolean hasWallet = false;
    try (Connection con = DBConnection.getConnection()) {
        String walletSql = "SELECT wallet_id FROM Wallets WHERE user_id = ?";
        try (PreparedStatement pstmt = con.prepareStatement(walletSql)) {
            pstmt.setInt(1, userId);
            try (ResultSet rs = pstmt.executeQuery()) { if (rs.next()) hasWallet = true; }
        }
    } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>NexGen Premium Seller Dashboard</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root { --bg: #0b0f19; --card: rgba(255, 255, 255, 0.05); --text: white; }
        .light-mode { --bg: #f8fafc; --card: rgba(0, 0, 0, 0.05); --text: #1e293b; }
        body { font-family: 'Inter', sans-serif; background: var(--bg); color: var(--text); transition: 0.3s; }
        .glass-card { background: var(--card); backdrop-filter: blur(15px); border: 1px solid rgba(128, 128, 128, 0.1); }
        .sidebar-item { transition: all 0.3s ease; }
        .sidebar-item.active { background: #f97316; color: white; box-shadow: 0 4px 15px rgba(249, 115, 22, 0.3); }
        .tab-content { display: none; animation: fadeIn 0.4s ease-in-out; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body class="flex min-h-screen">

    <aside class="w-72 border-r border-slate-500/10 p-6 flex flex-col gap-8 fixed h-full glass-card">
        <div class="text-2xl font-black"><span class="text-[#f97316]">Nex</span>Gen</div>
        <nav class="flex flex-col gap-3">
            <div class="sidebar-item active p-4 rounded-xl cursor-pointer" onclick="switchTab('post-product', this)"><i class="fa-solid fa-plus mr-3"></i>Add Product</div>
            <div class="sidebar-item p-4 rounded-xl cursor-pointer hover:bg-black/5" onclick="switchTab('manage-products', this)"><i class="fa-solid fa-box-open mr-3"></i>Manage Products</div>
            <div class="sidebar-item p-4 rounded-xl cursor-pointer hover:bg-black/5" onclick="handleWalletClick(<%=hasWallet%>)"><i class="fa-solid fa-wallet mr-3"></i>Banking</div>
            <div class="sidebar-item p-4 rounded-xl cursor-pointer hover:bg-black/5" onclick="switchTab('sales-history', this)"><i class="fa-solid fa-receipt mr-3"></i>Sales History</div>
            <div class="sidebar-item p-4 rounded-xl cursor-pointer hover:bg-black/5" onclick="switchTab('contract-info', this)"><i class="fa-solid fa-file-signature mr-3"></i>Contracts</div>
            <div class="sidebar-item p-4 rounded-xl cursor-pointer hover:bg-black/5" onclick="switchTab('seller-chat', this)"><i class="fa-solid fa-comments mr-3"></i>Support Chat</div>
            <div class="sidebar-item p-4 rounded-xl cursor-pointer hover:bg-black/5" onclick="switchTab('my-profile', this)"><i class="fa-solid fa-user-circle mr-3"></i>My Profile</div>
        </nav>
        <div class="mt-auto flex flex-col gap-4">
            <a href="home.jsp" class="p-3 text-center rounded-xl bg-blue-500/10 text-blue-400 hover:bg-blue-500/20 transition">
                <i class="fa-solid fa-user mr-2"></i> Switch to Customer View
            </a>
            <button onclick="toggleTheme()" class="p-3 rounded-xl border border-slate-500/20 hover:bg-slate-500/10 transition"><i class="fa-solid fa-circle-half-stroke mr-2"></i> Toggle Theme</button>
            <a href="logout" class="block text-rose-500 p-2 text-sm text-center"><i class="fa-solid fa-arrow-right-from-bracket mr-2"></i>Logout</a>
        </div>
    </aside>

    <main class="ml-72 flex-1 p-10">
        <h1 class="text-4xl font-bold mb-10 tracking-tight">Dashboard Control Panel</h1>

        <div id="post-product" class="tab-content block glass-card p-8 rounded-3xl">
            <h2 class="text-2xl font-bold mb-6">Upload Product</h2>
            <form action="AddProduct" method="POST" enctype="multipart/form-data" class="grid grid-cols-2 gap-6">
                <input type="text" name="productName" placeholder="Product Name" class="col-span-2 p-4 bg-transparent border border-slate-500/20 rounded-xl focus:ring-2 focus:ring-[#f97316] outline-none" required>
                <input type="number" name="productPrice" placeholder="Price (MMK)" class="p-4 bg-transparent border border-slate-500/20 rounded-xl focus:ring-2 focus:ring-[#f97316] outline-none" required>
                <input type="number" name="productStock" value="1" class="p-4 bg-transparent border border-slate-500/20 rounded-xl focus:ring-2 focus:ring-[#f97316] outline-none" required>
                
                <select name="productCategory" class="col-span-2 p-4 bg-transparent border border-slate-500/20 rounded-xl outline-none focus:ring-2 focus:ring-[#f97316]" required>
                    <option value="">Select a Category</option>
                    <% try (Connection con = DBConnection.getConnection()) {
                        String sql = "SELECT category_id, category_name FROM categories";
                        try (PreparedStatement ps = con.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
                            while(rs.next()) { %>
                                <option value="<%=rs.getInt("category_id")%>"><%=rs.getString("category_name")%></option>
                    <% } } } catch (Exception e) { e.printStackTrace(); } %>
                </select>

                <textarea name="productDesc" placeholder="Description" class="col-span-2 p-4 bg-transparent border border-slate-500/20 rounded-xl outline-none focus:ring-2 focus:ring-[#f97316]" rows="4"></textarea>
                <input type="file" name="productImage" class="col-span-2 p-4 border border-dashed border-slate-500/30 rounded-xl" required>
                <button type="submit" class="col-span-2 bg-[#f97316] hover:bg-[#ea580c] text-white py-4 rounded-xl font-bold transition-all shadow-lg shadow-[#f97316]/20">Publish Product</button>
            </form>
        </div>

        <div id="manage-products" class="tab-content"><jsp:include page="product_management.jsp" /></div>
        <div id="my-wallet" class="tab-content"><jsp:include page="wallet_management.jsp" /></div>
        <div id="sales-history" class="tab-content"><jsp:include page="sales_history.jsp" /></div>
        <div id="contract-info" class="tab-content glass-card p-8 rounded-3xl"><jsp:include page="seller_contract.jsp" /></div>
        <div id="seller-chat" class="tab-content"><jsp:include page="seller_chat.jsp" /></div>
        <div id="my-profile" class="tab-content"><jsp:include page="profile1.jsp" /></div>
    </main>

    <script>
        function toggleTheme() { document.body.classList.toggle('light-mode'); }
        function switchTab(tabId, element) {
            document.querySelectorAll('.tab-content').forEach(t => t.style.display = 'none');
            document.querySelectorAll('.sidebar-item').forEach(m => m.classList.remove('active'));
            document.getElementById(tabId).style.display = 'block';
            if(element) element.classList.add('active');
        }
        function handleWalletClick(hasWallet) {
            if (!hasWallet) window.location.href = "wallet_singup.jsp";
            else switchTab('my-wallet', document.querySelector('[onclick*="my-wallet"]'));
        }
    </script>
</body>
</html>