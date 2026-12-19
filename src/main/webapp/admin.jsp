<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection"%>
<%
    String adminEmail = (String) session.getAttribute("userEmail");
    if (adminEmail == null) { response.sendRedirect("login.jsp?error=Please login first."); return; }
    
    double adminProfit = 0, escrowBalance = 0;
    int activeSellers = 0;
    try (Connection con = DBConnection.getConnection()) {
        if (con != null) {
            try (Statement stmt = con.createStatement(); ResultSet rs1 = stmt.executeQuery("SELECT SUM(total_amount * 0.05) FROM Orders WHERE order_status = 'Delivered'")) { if (rs1.next()) adminProfit = rs1.getDouble(1); }
            try (Statement stmt = con.createStatement(); ResultSet rs2 = stmt.executeQuery("SELECT SUM(total_amount) FROM Orders WHERE escrow_status = 'Held_by_Admin'")) { if (rs2.next()) escrowBalance = rs2.getDouble(1); }
            try (Statement stmt = con.createStatement(); ResultSet rs4 = stmt.executeQuery("SELECT COUNT(*) FROM Sellers WHERE status = 'Approved'")) { if (rs4.next()) activeSellers = rs4.getInt(1); }
        }
    } catch (Exception e) { e.printStackTrace(); }
%>
<!DOCTYPE html>
<html lang="en" class="dark">
<head>
    <meta charset="UTF-8">
    <title>NexGen | Admin Hub</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script>
        tailwind.config = {
            darkMode: 'class',
        }
    </script>
    <style>
        /* သင့် UI အခွံတစ်ခုလုံးအတွက် Theme Transition */
        body { 
            font-family: 'Plus Jakarta Sans', sans-serif;
            transition: background-color 0.3s ease, color 0.3s ease;
            background-color: #f8fafc; /* Light default */
            color: #1e293b;
        }
        .dark body { 
            background-color: #0f172a; /* Dark default */
            color: #f1f5f9;
        }

        /* Sidebar Theme Styles */
        .sidebar-container { 
            background-color: #ffffff; 
            border-right: 1px solid #e2e8f0;
            transition: all 0.3s ease;
        }
        .dark .sidebar-container { 
            background-color: #1e293b; 
            border-color: #334155; 
        }

        /* Nav Item Styles */
        .nav-item { cursor: pointer; transition: all 0.3s ease; padding: 12px 16px; border-radius: 12px; margin: 4px 20px; font-weight: 600; color: #64748b; }
        .nav-item:hover { background-color: #fef3c7; color: #d97706; }
        .dark .nav-item { color: #94a3b8; }
        .dark .nav-item:hover { background-color: #334155; color: #fbbf24; }
        .nav-item.active { background-color: #f59e0b; color: white !important; }

        /* Stat Card Styles */
        .stat-card { background: white; border: 1px solid #e2e8f0; transition: all 0.3s ease; }
        .dark .stat-card { background: #1e293b; border-color: #334155; }
    </style>
</head>
<body>

    <aside class="sidebar-container fixed left-0 top-0 h-full w-[280px] p-4">
        <div class="text-2xl font-black mb-8 px-4 text-slate-900 dark:text-white">NEX<span style="color:#f59e0b">GEN</span></div>
        
        <nav class="flex-1 flex flex-col gap-1">
            <div onclick="switchTab('analytics', this)" class="nav-item active"><i class="fa-solid fa-chart-line mr-3"></i> Analytics</div>
            <div onclick="switchTab('wallets', this)" class="nav-item"><i class="fa-solid fa-wallet mr-3"></i> Wallet Approvals</div>
            <div onclick="switchTab('escrow', this)" class="nav-item"><i class="fa-solid fa-shield-halved mr-3"></i> Escrow Management</div>
            <div onclick="switchTab('users', this)" class="nav-item"><i class="fa-solid fa-users mr-3"></i> User Mgmt</div>
            <div onclick="switchTab('contracts', this)" class="nav-item"><i class="fa-solid fa-file-contract mr-3"></i> Contracts</div>
            <div onclick="switchTab('chat', this)" class="nav-item"><i class="fa-solid fa-headset mr-3"></i> Support Chat</div>
        </nav>

        <div class="p-4 border-t dark:border-slate-700">
            <button onclick="toggleTheme()" class="w-full flex items-center gap-3 p-3 mb-2 rounded-xl bg-slate-100 dark:bg-slate-800 font-bold text-sm">
                <i class="fa-solid fa-circle-half-stroke"></i> Toggle Theme
            </button>
            <a href="logout" class="flex items-center gap-3 p-3 rounded-xl text-rose-500 hover:bg-rose-50 dark:hover:bg-rose-900/20 font-bold text-sm">
                <i class="fa-solid fa-right-from-bracket"></i> Logout
            </a>
        </div>
    </aside>

    <main class="ml-[280px] p-10">
        <h1 id="panel-title" class="text-3xl font-extrabold mb-8 text-slate-900 dark:text-white">Core Analytics</h1>

        <section id="analytics" class="tab-content active">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
                <div class="stat-card rounded-2xl p-6 shadow-sm">
                    <p class="text-xs font-bold text-slate-400 mb-2 uppercase">Total Profit</p>
                    <h2 class="text-3xl font-black"><%= String.format("%,.0f", adminProfit) %> <span class="text-sm font-normal opacity-50">MMK</span></h2>
                </div>
                <div class="stat-card rounded-2xl p-6 shadow-sm">
                    <p class="text-xs font-bold text-slate-400 mb-2 uppercase">Escrow Held</p>
                    <h2 class="text-3xl font-black text-[#f59e0b]"><%= String.format("%,.0f", escrowBalance) %> <span class="text-sm font-normal opacity-50">MMK</span></h2>
                </div>
                <div class="stat-card rounded-2xl p-6 shadow-sm">
                    <p class="text-xs font-bold text-slate-400 mb-2 uppercase">Active Stores</p>
                    <h2 class="text-3xl font-black"><%= activeSellers %> <span class="text-sm font-normal opacity-50">Stores</span></h2>
                </div>
            </div>
        </section>

        <section id="wallets" class="tab-content hidden"><jsp:include page="admin_wallet_requests.jsp" /></section>
        <section id="escrow" class="tab-content hidden"><jsp:include page="escrow_management.jsp" /></section>
        <section id="users" class="tab-content hidden"><jsp:include page="user_management.jsp" /></section>
        <section id="contracts" class="tab-content hidden"><jsp:include page="contracts_management.jsp" /></section>
        <section id="chat" class="tab-content hidden"><jsp:include page="admin_chat.jsp" /></section>
    </main>

    <script>
        // အဓိက Theme Toggle Function
        function toggleTheme() {
            document.documentElement.classList.toggle('dark');
        }

        // Tab Switching Logic
        function switchTab(id, el) {
            document.querySelectorAll('.tab-content').forEach(t => t.classList.add('hidden'));
            document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));
            document.getElementById(id).classList.remove('hidden');
            el.classList.add('active');
            
            const titles = { 
                'analytics': 'Core Analytics', 'wallets': 'Wallet Approvals', 
                'escrow': 'Escrow Management', 'users': 'User Management', 
                'contracts':  'Contract Ledger' , 'chat': 'Support Chat' 
            };
            document.getElementById('panel-title').innerText = titles[id];
        }
    </script>
</body>
</html>