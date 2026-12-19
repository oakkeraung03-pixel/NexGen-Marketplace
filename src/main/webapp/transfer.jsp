<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection"%>

<%
    // --- 1. SESSION & USER DATA CHECK ---
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("login.jsp");
        return; 
    }

    int userId = 0;
    double balance = 0;

    try (Connection con = DBConnection.getConnection()) {
        String sql = "SELECT u.user_id, w.balance FROM Users u LEFT JOIN Wallets w ON u.user_id = w.user_id WHERE u.email = ?";
        PreparedStatement pstmt = con.prepareStatement(sql);
        pstmt.setString(1, userEmail);
        ResultSet rs = pstmt.executeQuery();
        if (rs.next()) {
            userId = rs.getInt("user_id");
            balance = rs.getDouble("balance");
        }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>NexGen Bank - Transfer Funds</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Space Grotesk', sans-serif; background-color: #020617; }
        .glass-panel { background: rgba(15, 23, 42, 0.6); backdrop-filter: blur(20px); border: 1px solid rgba(255, 255, 255, 0.05); }
    </style>
</head>
<body class="min-h-screen text-slate-200 p-4 md:p-10 bg-[radial-gradient(ellipse_at_top_right,_var(--tw-gradient-stops))] from-indigo-900/20 via-slate-950 to-black">

    <div class="max-w-md mx-auto mt-12">
        <div class="flex justify-between items-center mb-8">
            <h1 class="text-sm font-bold uppercase tracking-[0.2em]">NexGen <span class="text-blue-400">Transfer</span></h1>
            <a href="wallet_management.jsp" class="text-[10px] font-black uppercase tracking-widest border border-white/10 px-4 py-2 rounded-full hover:bg-white hover:text-black transition-all">Back</a>
        </div>

        <div class="glass-panel p-6 rounded-[2rem] border border-indigo-500/20 mb-6 bg-gradient-to-br from-indigo-950/40 to-slate-900/50">
            <p class="text-[10px] font-black uppercase tracking-[0.2em] opacity-40 mb-1">Available Balance</p>
            <h2 class="text-3xl font-bold tracking-tighter text-blue-400">
                <%= String.format("%,.0f", balance) %> <span class="text-xs font-normal opacity-40">MMK</span>
            </h2>
        </div>

        <div class="glass-panel rounded-[2.5rem] p-8 shadow-2xl">
            <form action="TransferServlet" method="POST" class="space-y-6">
                
                <div>
                    <label class="block text-[10px] font-black uppercase tracking-widest opacity-60 mb-2">Recipient Email (သူငယ်ချင်း Email)</label>
                    <div class="relative">
                        <span class="absolute inset-y-0 left-0 flex items-center pl-4 opacity-40">
                            <i class="fas fa-user"></i>
                        </span>
                        <input type="email" name="recipient_email" required
                               class="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-12 pr-4 text-sm focus:outline-none focus:border-blue-500 transition-all text-white placeholder-slate-600"
                               placeholder="example@gmail.com">
                    </div>
                </div>

                <div>
                    <label class="block text-[10px] font-black uppercase tracking-widest opacity-60 mb-2">Amount to Transfer (လွှဲမည့်ပမာဏ)</label>
                    <div class="relative">
                        <span class="absolute inset-y-0 left-0 flex items-center pl-4 opacity-40 font-bold text-xs">
                            MMK
                        </span>
                        <input type="number" name="amount" min="100" step="1" required
                               class="w-full bg-white/5 border border-white/10 rounded-2xl py-4 pl-14 pr-4 text-sm focus:outline-none focus:border-blue-500 transition-all text-white font-bold"
                               placeholder="0">
                    </div>
                </div>

                <div>
                    <label class="block text-[10px] font-black uppercase tracking-widest opacity-60 mb-2">Notes (မှတ်ချက် - Optional)</label>
                    <input type="text" name="notes"
                           class="w-full bg-white/5 border border-white/10 rounded-2xl py-4 px-4 text-sm focus:outline-none focus:border-blue-500 transition-all text-white placeholder-slate-600"
                           placeholder="What is this for?">
                </div>

                <button type="submit" 
                        class="w-full bg-blue-600 hover:bg-blue-500 text-white font-black uppercase tracking-widest py-4 rounded-2xl shadow-lg shadow-blue-500/20 transition-all text-xs mt-4">
                    Confirm & Send <i class="fas fa-paper-plane ml-2"></i>
                </button>

            </form>
        </div>
    </div>

<% 
    } catch (Exception e) { 
        out.println("<div class='p-10 text-red-400 bg-red-900/10 rounded-3xl'>Error: " + e.getMessage() + "</div>");
    } 
%>
</body>
</html>