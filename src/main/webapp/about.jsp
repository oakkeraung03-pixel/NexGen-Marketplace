<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.nexgen.model.CartItem" %>
<%
    String userEmail = (String) session.getAttribute("userEmail");
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    int cartCount = (cart != null) ? cart.size() : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>NexGen Marketplace - About Us</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <script src="https://cdn.tailwindcss.com"></script>
    <style> 
        body { 
            background-color: #f8fafc; 
            color: #1e293b; 
            font-family: 'Plus Jakarta Sans', sans-serif; 
        }
        .glass-panel { 
            background: #ffffff; 
            border: 1px solid #e2e8f0; 
            border-radius: 28px; 
            box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1);
        }
    </style>
</head>
<body>

    <div class="max-w-5xl mx-auto p-6 md:p-12">
    
    <a href="home.jsp" class="inline-flex items-center gap-2 text-slate-500 hover:text-black mb-8 transition-colors">
            <i class="fas fa-arrow-left"></i> Back to Shop
        </a>
        
        <div class="mb-10 text-center">
            <h1 class="text-4xl font-extrabold text-slate-900 tracking-tight mb-2">About Our Platform</h1>
            <p class="text-sm text-slate-500">Discover the visionaries and the technology behind NexGen Premium Mall. ✨</p>
        </div>

        <div class="glass-panel p-8 mb-10 relative overflow-hidden">
            <div class="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-blue-600 to-indigo-600"></div>
            <div class="flex flex-col md:flex-row gap-8 items-center">
                <div class="w-20 h-20 bg-blue-50 border border-blue-100 rounded-2k flex items-center justify-center text-blue-600 text-4xl shrink-0">
                    <i class="fa-solid fa-graduation-cap"></i>
                </div>
                <div>
                    <h2 class="text-xl font-bold text-slate-900 mb-2">NexGen Marketplace Project</h2>
                    <p class="text-sm leading-relaxed text-slate-600">
                        Welcome to <strong>NexGen Mall</strong>, a next-generation premium e-commerce marketplace platform built using advanced enterprise Java architecture. This project showcases dynamic database management, premium UI engineering, and secure user account/wallet systems. Designed meticulously to optimize high-performance shopping experiences.
                    </p>
                </div>
            </div>
        </div>

        <div class="mb-6 pl-2 text-center">
            <h3 class="text-lg font-bold text-slate-700 uppercase tracking-wider text-xs"><i class="fa-solid fa-users-gear text-blue-600 mr-2"></i> Our Creative Core Team</h3>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-6">
            
            <div class="glass-panel p-6 flex flex-col items-center text-center transition-all duration-300 hover:shadow-lg">
                <div class="w-24 h-24 rounded-full p-1 bg-gradient-to-tr from-blue-500 to-indigo-600 mb-4 shadow-xl shrink-0 overflow-hidden">
                    <img src="${pageContext.request.contextPath}/resources/img/kyaw_win_oo.jpg" 
                         class="w-full h-full object-cover aspect-square rounded-full"
                         alt="Kyaw Win Oo">
                </div>
                
                <h4 class="text-lg font-bold text-slate-900">Mr.Oakker Aung</h4>
                <span class="text-xs font-bold text-indigo-600 uppercase tracking-widest mb-3">Project Lead & Architect</span>
                <p class="text-xs text-slate-500 leading-relaxed mb-4">
                    Full-stack Java Developer specializing in Spring, JSP, Servlets, and premium front-end engineering frameworks.
                </p>
                
                <div class="flex gap-3 mt-auto">
                    <a href="mailto:oakkeraung03@gmail.com" class="w-8 h-8 rounded-xl bg-slate-100 hover:bg-red-100 text-slate-600 hover:text-red-600 flex items-center justify-center text-xs transition-all"><i class="fas fa-envelope"></i></a>
                    <a href="#" class="w-8 h-8 rounded-xl bg-slate-100 hover:bg-slate-800 text-slate-600 hover:text-white flex items-center justify-center text-xs transition-all"><i class="fab fa-github"></i></a>
                </div>
            </div>

            <div class="glass-panel p-6 flex flex-col items-center text-center transition-all duration-300 hover:shadow-lg">
                <div class="w-24 h-24 rounded-full p-1 bg-gradient-to-tr from-purple-500 to-pink-500 mb-4 shadow-xl shrink-0 overflow-hidden">
                    <img src="${pageContext.request.contextPath}/resources/img/team_mamber_3.jpg" 
                         class="w-full h-full object-cover aspect-square rounded-full"
                         alt="Aung Khant Tu">
                </div>
                
                <h4 class="text-lg font-bold text-slate-900">Mr.Bhone Mynit Aung</h4>
                <span class="text-xs font-bold text-purple-600 uppercase tracking-widest mb-3">Database Engineer</span>
                <p class="text-xs text-slate-500 leading-relaxed mb-4">
                    Database Administration specialist focusing on MySQL query structure tuning, schema optimizations, and connection pooling.
                </p>
                
                 <div class="flex gap-3 mt-auto">
                    <a href="mailto:bhonemyintag26@gmail.com" class="w-8 h-8 rounded-xl bg-slate-100 hover:bg-red-100 text-slate-600 hover:text-red-600 flex items-center justify-center text-xs transition-all"><i class="fas fa-envelope"></i></a>
                    <a href="https://github.com/barou-crypto" class="w-8 h-8 rounded-xl bg-slate-100 hover:bg-slate-800 text-slate-600 hover:text-white flex items-center justify-center text-xs transition-all"><i class="fab fa-github"></i></a>
                </div>
            </div>

            <div class="glass-panel p-6 flex flex-col items-center text-center transition-all duration-300 hover:shadow-lg">
                <div class="w-24 h-24 rounded-full p-1 bg-gradient-to-tr from-emerald-500 to-teal-500 mb-4 shadow-xl shrink-0 overflow-hidden">
                    <img src="${pageContext.request.contextPath}/resources/img/team_mamber_2.jpg" 
                         class="w-full h-full object-cover aspect-square rounded-full"
                         alt="Kyaw Win">
                </div>
                
                <h4 class="text-lg font-bold text-slate-900">Mr.Aung Min Khant</h4>
                <span class="text-xs font-bold text-emerald-600 uppercase tracking-widest mb-3">UI/UX Designer</span>
                <p class="text-xs text-slate-500 leading-relaxed mb-4">
                    Creative UI Developer designing premium modern responsive layouts, custom interactive widgets, and aesthetic flows.
                </p>
                
                 <div class="flex gap-3 mt-auto">
                    <a href="mailto:aungminnkhant2023@gmail.com" class="w-8 h-8 rounded-xl bg-slate-100 hover:bg-red-100 text-slate-600 hover:text-red-600 flex items-center justify-center text-xs transition-all"><i class="fas fa-envelope"></i></a>
                    <a href="https://github.com/blade-khant" class="w-8 h-8 rounded-xl bg-slate-100 hover:bg-slate-800 text-slate-600 hover:text-white flex items-center justify-center text-xs transition-all"><i class="fab fa-github"></i></a>
                </div>
            </div>

        </div>
    </div>

</body>
</html>