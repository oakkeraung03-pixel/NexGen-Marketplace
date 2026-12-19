<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>

<%
Integer userId = (Integer) session.getAttribute("userId");

boolean hasContract = false;
boolean isPending = false; // Pending status အတွက် အသစ်ထည့်လိုက်ပါတယ်

String sName = "";
String sLic = "";
String sNrc = "";
String sPhone = "";
String sEnd = "";

if (userId != null) {
    try (Connection con = DBConnection.getConnection()) {
        // Active contract ကို အရင်စစ်မယ်
        String sql = "SELECT cr.shop_name, cr.business_license, cr.nrc_number, cr.phone_number, c.end_date " +
                     "FROM contracts c INNER JOIN contract_requests cr ON c.seller_id = cr.user_id " +
                     "WHERE c.seller_id = ? AND c.status = 'Active' LIMIT 1";
        
        try (PreparedStatement pst = con.prepareStatement(sql)) {
            pst.setInt(1, userId);
            try (ResultSet rs = pst.executeQuery()) {
                if (rs.next()) {
                    hasContract = true;
                    sName = rs.getString("shop_name");
                    sLic = rs.getString("business_license");
                    sNrc = rs.getString("nrc_number");
                    sPhone = rs.getString("phone_number");
                    Date endDate = rs.getDate("end_date");
                    sEnd = (endDate != null) ? endDate.toString() : "Not Set";
                }
            }
        }

        // Active မဟုတ်ရင် Pending ရှိမရှိ ထပ်စစ်မယ်
        if (!hasContract) {
            String pendingSql = "SELECT status FROM contract_requests WHERE user_id = ? AND status = 'Pending' LIMIT 1";
            try (PreparedStatement pstP = con.prepareStatement(pendingSql)) {
                pstP.setInt(1, userId);
                try (ResultSet rsP = pstP.executeQuery()) {
                    if (rsP.next()) {
                        isPending = true;
                    }
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
}
%>

<div class="max-w-4xl mx-auto p-10">
    <% if (hasContract) { %>
      <div class="bg-white p-10 rounded-[2rem] shadow-2xl border border-slate-100 max-w-2xl mx-auto">
    <div class="border-b-2 border-slate-900 pb-8 mb-8 text-center">
        <h2 class="text-3xl font-black uppercase tracking-widest text-slate-900">Partnership Agreement</h2>
        <p class="text-sm text-slate-500 mt-2">NexGen Marketplace & <%= sName %></p>
    </div>

    <div class="space-y-6 text-sm text-slate-700 leading-relaxed text-justify">
        <p>This Partnership Agreement is entered into by and between <strong>NexGen Marketplace</strong> and the undersigned merchant, <strong><%= sName %></strong>.</p>
        
        <div class="bg-slate-50 p-6 rounded-2xl border border-slate-200 space-y-4">
            <h4 class="font-bold text-slate-900">1. Services & Commissions</h4>
            <p>The Merchant agrees to list products on the NexGen platform. NexGen charges a flat <strong>5% service fee</strong> on every successful transaction.</p>
            
            <h4 class="font-bold text-slate-900">2. Prohibited Items</h4>
            <p>Selling illegal, counterfeit, or hazardous materials is strictly prohibited. Violation will lead to immediate account termination.</p>
            
            <h4 class="font-bold text-slate-900">3. Vendor Obligations</h4>
            <p>Vendors must ensure all product descriptions are accurate and provide 24/7 customer service support.</p>
        </div>

        <div class="grid grid-cols-2 gap-4 text-xs">
            <p><strong>License Number:</strong> <%= sLic %></p>
            <p><strong>NRC Number:</strong> <%= sNrc %></p>
            <p><strong>Phone Number:</strong> <%= sPhone %></p>
            <p><strong>Contract Ends:</strong> <%= sEnd %></p>
        </div>
    </div>

    <div class="mt-12 text-center">
        <button onclick="window.print()" class="px-10 py-4 bg-slate-900 text-white rounded-2xl font-bold hover:bg-[#f97316] transition-all">
            <i class="fas fa-print mr-2"></i> Print Agreement
        </button>
    </div>
</div>
    <% } else if (isPending) { %>
        <div class="bg-amber-50 p-12 rounded-[2rem] shadow-xl border border-amber-200 text-center">
            <i class="fas fa-clock text-5xl text-amber-500 mb-6"></i>
            <h1 class="text-3xl font-black text-amber-900 mb-4 uppercase">Application Pending</h1>
            <p class="text-amber-800 text-lg">သင်၏ Contract လျှောက်ထားမှုကို Admin မှ စစ်ဆေးနေဆဲဖြစ်ပါသည်။ 24 နာရီစောင့်ဆ်ိုင်းပေးပါခင်ဗျာ။</p>
        </div>
    <% } else { %>
<div class="bg-white p-10 rounded-[2rem] shadow-2xl border border-slate-100 max-w-2xl mx-auto">
    <h1 class="text-3xl font-black text-center mb-2 uppercase text-slate-900">NexGen Partnership Agreement</h1>
    <p class="text-center text-slate-500 mb-8 text-sm">Please read the terms carefully before submitting.</p>

    <div class="h-64 overflow-y-auto p-6 bg-slate-50 rounded-2xl border border-slate-200 mb-6 text-sm text-slate-600 space-y-4">
        <h4 class="font-bold text-slate-900">1. Service & Commissions</h4>
        <p>NexGen charges a flat commission fee of X% on every successful sale. Payouts are processed weekly.</p>
        
        <h4 class="font-bold text-slate-900">2. Prohibited Items</h4>
        <p>Selling illegal, counterfeit, or hazardous materials is strictly prohibited. Violation will lead to immediate account termination.</p>
        
        <h4 class="font-bold text-slate-900">3. Vendor Obligations</h4>
        <p>Vendors must ensure all product descriptions are accurate and provide 24/7 customer service support regarding order queries.</p>
    </div>

    <form id="contractForm" action="SubmitContractServlet" method="POST" class="space-y-6">
        <div class="grid grid-cols-2 gap-4">
            <input type="text" name="shopName" placeholder="Shop Name" class="p-4 bg-slate-50 rounded-2xl border border-slate-200 w-full" required>
            <input type="text" name="license" placeholder="License Number" class="p-4 bg-slate-50 rounded-2xl border border-slate-200 w-full" required>
            <input type="text" name="nrcNumber" placeholder="NRC Number" class="p-4 bg-slate-50 rounded-2xl border border-slate-200 w-full" required>
            <input type="tel" name="phoneNumber" placeholder="Phone Number" class="p-4 bg-slate-50 rounded-2xl border border-slate-200 w-full" required>
            
            <div class="col-span-2">
                <label class="text-[10px] font-black text-slate-400 uppercase tracking-widest ml-1">Contract Duration</label>
                <select name="contractYears" class="w-full p-4 bg-slate-50 rounded-2xl mt-1 text-slate-900 font-bold border border-slate-200" required>
                    <option value="" disabled selected>Select contract duration</option>
                    <option value="1">1 Year</option>
                    <option value="2">2 Years</option>
                    <option value="3">3 Years</option>
                    <option value="4">4 Years</option>
                    <option value="5">5 Years</option>
                </select>
            </div>
        </div>

        <label class="flex items-center gap-3 text-sm text-slate-700">
            <input type="checkbox" required class="w-5 h-5 accent-[#f97316]">
            <span>I have read and agree to all NexGen Partnership terms and conditions.</span>
        </label>

        <button type="submit" class="w-full bg-[#f97316] text-white py-4 rounded-2xl font-bold uppercase hover:bg-[#ea580c] transition">
            Sign & Submit Agreement
        </button>
    </form>
</div>
            <% } %>
</div>

<script>
    const endDateInput = document.getElementById('endDate');
    if(endDateInput) {
        const today = new Date();
        const oneYearLater = new Date();
        oneYearLater.setFullYear(today.getFullYear() + 1);
        endDateInput.setAttribute('min', oneYearLater.toISOString().split('T')[0]);
        
        const form = document.getElementById('contractForm');
        if(form) {
            form.addEventListener('submit', function(e) {
                const selectedDate = new Date(endDateInput.value);
                if (selectedDate < oneYearLater) {
                    e.preventDefault();
                    alert("Contract သည် အနည်းဆုံး (၁) နှစ်စာ ဖြစ်ရပါမည်။");
                }
            });
        }
    }
</script>