<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.nexgen.model.Order, com.dao.ProductDAO" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) { response.sendRedirect("login.jsp"); return; }
    ProductDAO dao = new ProductDAO();
    List<Order> myOrders = dao.getOrdersByUserId(userId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Orders | NexGen</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;600;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Inter', sans-serif; background: #0b0f19; color: white; }
        .glass-card { background: rgba(255, 255, 255, 0.03); backdrop-filter: blur(15px); border: 1px solid rgba(255, 255, 255, 0.1); transition: 0.3s; }
        .glass-card:hover { border-color: #f97316; transform: translateY(-2px); }
        .badge { background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(255, 255, 255, 0.1); }
    </style>
</head>
<body class="p-6 md:p-10">

    <div class="max-w-3xl mx-auto">
        <div class="flex items-center justify-between mb-8">
            <a href="home.jsp" class="flex items-center gap-2 text-slate-400 hover:text-[#f97316] transition duration-300">
                <i class="fa-solid fa-arrow-left"></i> Back to Home
            </a>
            <div class="flex items-center gap-3">
                <i class="fa-solid fa-receipt text-3xl text-[#f97316]"></i>
                <h2 class="text-3xl font-bold">My Orders</h2>
            </div>
        </div>
        
       <% if(myOrders == null || myOrders.isEmpty()) { %>
        <div class="glass-card p-10 rounded-3xl text-center text-slate-500">
            <i class="fa-solid fa-box-open text-4xl mb-3"></i>
            <p>No orders found yet.</p>
        </div>
       <% } else { 
           // Grouping Logic: OrderId နှင့် SellerId/ShopName ကိုတွဲ၍ Group ခွဲခြင်း
           java.util.Map<String, java.util.List<Order>> groupedVouchers = new java.util.LinkedHashMap<>();
           for (Order o : myOrders) {
               // Shop Name ကို သေချာစေရန် ဆိုင်အလိုက် Group ခွဲခြင်း
               String shop = (o.getShopName() != null && !o.getShopName().isEmpty()) ? o.getShopName() : "NexGen Merchant";
               String groupKey = o.getOrderId() + "_" + shop; 
               groupedVouchers.computeIfAbsent(groupKey, k -> new java.util.ArrayList<>()).add(o);
           }

           for (java.util.Map.Entry<String, java.util.List<Order>> entry : groupedVouchers.entrySet()) {
               java.util.List<Order> items = entry.getValue();
               Order first = items.get(0);
               
               // Voucher Total တွက်ချက်ခြင်း
               double totalVoucherAmount = 0;
               for(Order o : items) {
                   totalVoucherAmount += o.getTotalAmount();
               }
       %>
        <div class="glass-card p-6 rounded-2xl mb-5">
            <div class="flex justify-between items-start">
                <div class="flex items-center gap-5">
                    <div class="w-12 h-12 rounded-full bg-[#f97316]/10 flex items-center justify-center text-[#f97316]">
                        <i class="fa-solid fa-file-invoice"></i>
                    </div>
                    <div>
                        <h3 class="font-bold text-lg">Voucher #ORD-<%= first.getOrderId() %></h3>
                        <p class="text-xs text-orange-500/80 font-bold mt-1 uppercase tracking-wider">
                            <i class="fa-solid fa-store mr-1"></i> Shop: <%= (first.getShopName() != null && !first.getShopName().isEmpty()) ? first.getShopName() : "NexGen Merchant" %>
                        </p>
                    </div>
                </div>

                <div>
                    <% 
// --- orders.jsp ၏ Status Check အပိုင်း ---
String ship = (first.getShippingInfoStatus() != null) ? first.getShippingInfoStatus().trim() : "";
String escrow = (first.getEscrowStatus() != null) ? first.getEscrowStatus() : "";
String orderStatus = (first.getOrderStatus() != null) ? first.getOrderStatus() : "";



// အဓိက logic: ပစ္စည်းရောက်ပြီ (Sent) ဖြစ်ပြီး Admin က ထိန်းချုပ်ထားတယ် (Held_by_Admin) ဆိုရင်



if ("Delivered".equalsIgnoreCase(orderStatus)) { %>
    <span class="text-xs font-bold text-green-500 badge px-4 py-2 rounded-full"><i class="fa-solid fa-check-double mr-1"></i> Delivered</span>
<% } else if ("Held_by_Admin".equalsIgnoreCase(escrow) && "Sent".equalsIgnoreCase(ship)) { %>
    <form action="ApproveDeliveryServlet" method="POST" onsubmit="return confirm('ပစ္စည်းရောက်ပြီဟု အတည်ပြုပါသလား?')">
        <input type="hidden" name="orderId" value="<%= first.getOrderId() %>">
        <input type="hidden" name="sellerId" value="<%= first.getSellerId() %>">
        <button type="submit" class="bg-[#f97316] hover:bg-[#ea580c] text-white text-xs font-bold px-6 py-3 rounded-xl transition-all">Approve Received</button>
    </form>
<% } else if ("Held_by_Admin".equalsIgnoreCase(escrow)) { %>
    <button disabled class="bg-slate-700 text-slate-400 text-xs font-bold px-6 py-3 rounded-xl cursor-not-allowed">Waiting for Admin</button>
<% } else { %>
    <span class="text-xs font-bold text-slate-400 badge px-4 py-2 rounded-full"><%= orderStatus %></span>
<% } %>
                </div>
            </div>

            <div class="mt-4 space-y-2 border-t border-white/5 pt-4">
                <% for(Order o : items) { %>
                    <div class="flex justify-between text-sm text-slate-400">
                        <span>• <%= o.getProductName() %></span>
                        <span><%= String.format("%,.0f", o.getTotalAmount()) %> MMK</span>
                    </div>
                <% } %>
            </div>

            <div class="mt-4 pt-3 border-t border-white/10 flex justify-between items-center">
                <span class="text-xs text-slate-500 uppercase tracking-widest">Voucher Total</span>
                <span class="text-lg font-bold text-[#f97316]"><%= String.format("%,.0f", totalVoucherAmount) %> MMK</span>
            </div>
        </div>
       <%  } 
       } %> 
    </div>
</body>
</html>