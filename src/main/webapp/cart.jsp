<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, java.util.ArrayList, com.nexgen.model.CartItem, com.nexgen.model.Product"%>

<%
    // Session ထဲက Cart ကို ဆွဲထုတ်ခြင်း
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null) cart = new ArrayList<>();

    double subtotal = 0;
    int cartCount = 0; // cartCount variable ကို ဒီနေရာမှာ သုံးပါ
    for (CartItem item : cart) {
        subtotal += item.getProduct().getPrice() * item.getQuantity();
        cartCount += item.getQuantity(); // စုစုပေါင်းအရေအတွက် တွက်ချက်ခြင်း
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>NexGen | My Cart</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { background: #090d16; color: white; font-family: 'Plus Jakarta Sans', sans-serif; }
        .glass-panel { background: rgba(255, 255, 255, 0.03); backdrop-filter: blur(25px); border: 1px solid rgba(255, 255, 255, 0.05); border-radius: 24px; }
    </style>
</head>
<body class="p-8">

    <div class="max-w-5xl mx-auto">
        <div class="flex items-center justify-between mb-8">
            <h1 class="text-3xl font-black">Shopping Cart (<%= cartCount %>)</h1>
            <a href="home.jsp" class="text-blue-400 hover:text-white transition"><i class="fa-solid fa-arrow-left mr-2"></i>Continue Shopping</a>
        </div>

        <%-- Error Handling Section --%>
        <% 
            String error = request.getParameter("error");
            if ("insufficient_funds".equals(error)) { %>
                <div class="glass-panel p-4 mb-6 border-red-500/50 bg-red-900/20 text-red-400 flex items-center gap-3">
                    <i class="fa-solid fa-wallet"></i>
                    <p>သင့် Wallet ထဲတွင် ငွေလက်ကျန် မလုံလောက်ပါ။</p>
                </div>
        <%  } else if ("insufficient_stock".equals(error)) { 
                String productName = request.getParameter("name"); %>
                <div class="glass-panel p-4 mb-6 border-red-500/50 bg-red-900/20 text-red-400 flex items-center gap-3">
                    <i class="fa-solid fa-box-open"></i>
                    <p><%= productName != null ? productName : "ပစ္စည်း" %> သည် လက်ကျန်မလုံလောက်တော့ပါ။</p>
                </div>
        <%  } %>

        <% if (cart.isEmpty()) { %>
            <div class="glass-panel p-20 text-center text-slate-400">
                <i class="fa-solid fa-cart-shopping text-5xl mb-4 opacity-20"></i>
                <p>Your cart is empty</p>
            </div>
        <% } else { %>
            <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">
                <div class="lg:col-span-2 space-y-4">
                    <% for (CartItem item : cart) { Product p = item.getProduct(); %>
                    <div class="glass-panel p-6 flex items-center gap-6">
                        <img src="displayImage?name=<%=p.getImageUrl()%>" class="w-20 h-20 object-cover rounded-xl border border-white/5">
                        <div class="flex-1">
                            <h3 class="font-bold text-lg"><%=p.getName()%></h3>
                            <p class="text-blue-400 font-semibold"><%=String.format("%,.0f", p.getPrice())%> MMK</p>
                        </div>
                        
                        <div class="flex items-center bg-black/40 rounded-lg p-1 border border-white/10">
                            <form action="updateCart" method="POST" class="inline">
                                <input type="hidden" name="productId" value="<%=p.getId()%>">
                                <input type="hidden" name="action" value="decrease">
                                <button type="submit" class="px-3 py-1 hover:text-blue-400 transition"><i class="fa-solid fa-minus"></i></button>
                            </form>
                            <span class="px-4 font-bold text-lg"><%=item.getQuantity()%></span>
                            <form action="updateCart" method="POST" class="inline">
                                <input type="hidden" name="productId" value="<%=p.getId()%>">
                                <input type="hidden" name="action" value="increase">
                                <button type="submit" class="px-3 py-1 hover:text-blue-400 transition"><i class="fa-solid fa-plus"></i></button>
                            </form>
                        </div>
                        
                        <a href="removeFromCart?id=<%=p.getId()%>" class="text-red-500 hover:bg-red-500/10 p-3 rounded-xl transition"><i class="fa-solid fa-trash"></i></a>
                    </div>
                    <% } %>
                </div>

                <div class="glass-panel p-8 h-fit">
                    <h2 class="text-xl font-bold mb-6">Summary</h2>
                    <div class="flex justify-between mb-6 text-lg">
                        <span>Total Payment</span>
                        <span class="font-black text-2xl text-blue-400"><%=String.format("%,.0f", subtotal)%> MMK</span>
                    </div>
                    <button onclick="document.getElementById('checkoutModal').classList.remove('hidden')" class="w-full bg-blue-600 hover:bg-blue-700 py-4 rounded-xl font-bold transition">
                        Secure Checkout
                    </button>
                </div>
            </div>
        <% } %>
    </div>
    
    <%-- Checkout Modal --%>
    <div id="checkoutModal" class="hidden fixed inset-0 bg-black/80 backdrop-blur-sm z-[2000] flex items-center justify-center p-4">
        <div class="glass-panel p-8 max-w-md w-full border border-white/10 shadow-2xl">
            <h2 class="text-xl font-bold mb-6 text-white">Delivery Details</h2>
            <form action="CheckoutServlet" method="POST">
                <div class="mb-4">
                    <label class="block text-sm text-slate-400 mb-2">Shipping Address</label>
                    <input type="text" name="shippingAddress" required class="w-full bg-black/40 border border-white/10 rounded-xl p-3 text-white focus:border-blue-500 outline-none">
                </div>
                <div class="mb-6">
                    <label class="block text-sm text-slate-400 mb-2">Phone Number</label>
                    <input type="text" name="phoneNumber" required class="w-full bg-black/40 border border-white/10 rounded-xl p-3 text-white focus:border-blue-500 outline-none">
                </div>
                <div class="flex gap-4">
                    <button type="button" onclick="document.getElementById('checkoutModal').classList.add('hidden')" class="flex-1 py-3 text-slate-400 font-semibold hover:text-white">Cancel</button>
                    <button type="submit" class="flex-1 bg-blue-600 text-white font-bold py-3 rounded-xl hover:bg-blue-700 transition">Confirm Order</button>
                </div>
            </form>
        </div>
    </div>
</body>
</html>