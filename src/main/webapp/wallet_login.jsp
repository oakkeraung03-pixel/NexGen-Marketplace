<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>NexGen Wallet Login</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;700&display=swap" rel="stylesheet">
</head>
<body class="min-h-screen text-slate-200 p-4 md:p-10 bg-[radial-gradient(ellipse_at_top_right,_var(--tw-gradient-stops))] from-blue-900/20 via-slate-950 to-black flex items-center justify-center">

    <div class="max-w-md w-full bg-slate-900/60 backdrop-blur-xl p-8 rounded-[2.5rem] border border-white/5 shadow-2xl">
        <h2 class="text-2xl font-bold text-center mb-2 uppercase tracking-wider text-blue-400">Wallet Terminal Login</h2>
        <p class="text-xs text-slate-400 text-center mb-6">Enter your main account credentials to access your wallet</p>

        <% if (request.getParameter("error") != null) { %>
            <div class="mb-4 p-3 bg-rose-500/10 border border-rose-500/20 text-rose-400 text-xs font-bold rounded-xl text-center">
                <%= request.getParameter("error") %>
            </div>
        <% } %>

        <form action="<%= request.getContextPath() %>/WalletLoginServlet" method="POST" class="space-y-5">
            <div>
                <label class="block text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Account Email</label>
                <input type="email" name="email" required 
                       class="w-full bg-white/5 border border-white/10 rounded-xl py-3.5 px-4 text-sm focus:outline-none focus:border-blue-500 text-white font-bold" 
                       placeholder="example@gmail.com">
            </div>

            <div>
                <label class="block text-[10px] font-black uppercase tracking-widest text-slate-400 mb-2">Password</label>
                <input type="password" name="password" required 
                       class="w-full bg-white/5 border border-white/10 rounded-xl py-3.5 px-4 text-sm focus:outline-none focus:border-blue-500 text-white font-bold" 
                       placeholder="••••••••">
            </div>

            <button type="submit" class="w-full bg-blue-600 hover:bg-blue-500 text-white font-black uppercase tracking-widest py-3.5 rounded-xl shadow-lg shadow-blue-600/20 transition-all text-xs">
                Access Wallet Terminal 🔓
            </button>
        </form>
        
        <div class="mt-6 text-center">
            <a href="wallet_singup.jsp" class="text-xs text-blue-400 hover:underline">Don't have a wallet yet? Activate Now</a>
        </div>
    </div>

</body>
</html>