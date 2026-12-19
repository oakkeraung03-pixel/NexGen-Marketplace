<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection"%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>NexGen Admin | Contract Management</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;600;800&display=swap" rel="stylesheet">
    <style>body { font-family: 'Plus Jakarta Sans', sans-serif; }</style>
</head>
<body class="bg-slate-950 p-6 md:p-10 text-slate-300">

<div class="max-w-6xl mx-auto">
    <div class="mb-12">
        <h1 class="text-3xl font-extrabold text-white tracking-tight">Contract Requests</h1>
        <p class="text-slate-500 font-medium">Manage and approve incoming merchant onboarding applications.</p>
    </div>

    <div class="bg-slate-900 rounded-[2rem] shadow-2xl border border-slate-800 overflow-hidden mb-12">
        <table class="w-full text-left border-collapse">
            <thead>
                <tr class="bg-slate-950/50 border-b border-slate-800 text-[11px] font-black text-slate-500 uppercase tracking-widest">
                    <th class="px-8 py-5">Req ID</th>
                    <th class="px-8 py-5">Merchant Info</th>
                    <th class="px-8 py-5">Contact (NRC/Phone)</th>
                    <th class="px-8 py-5">Action</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-800">
            <%
            try(Connection con = DBConnection.getConnection()) {
                String sql = "SELECT * FROM contract_requests WHERE status='Pending'";
                ResultSet rs = con.createStatement().executeQuery(sql);
                while(rs.next()) {
            %>
                <tr class="hover:bg-slate-950/50 transition-colors">
                    <td class="px-8 py-6 font-bold text-white">#<%= rs.getInt("id") %></td>
                    <td class="px-8 py-6 font-bold text-white"><%= rs.getString("shop_name") %></td>
                    <td class="px-8 py-6 text-xs text-slate-400">NRC: <%= rs.getString("nrc_number") %><br>Ph: <%= rs.getString("phone_number") %></td>
                    <td class="px-8 py-6 text-right">
                        <form action="ApproveContractServlet" method="POST" class="flex gap-2 justify-end items-end">
                            <input type="hidden" name="requestId" value="<%= rs.getInt("id") %>">
                            <input type="hidden" name="userId" value="<%= rs.getInt("user_id") %>">
                            <input type="hidden" name="shopName" value="<%= rs.getString("shop_name") %>">
                            <input type="hidden" name="license" value="<%= rs.getString("business_license") %>">
                            <input type="hidden" name="categories" value="<%= rs.getString("categories") %>">
                            <input type="hidden" name="nrcNumber" value="<%= rs.getString("nrc_number") %>">
                            <input type="hidden" name="phoneNumber" value="<%= rs.getString("phone_number") %>">
                            
                            <div class="flex flex-col text-left">
                                <label class="text-[9px] text-slate-500 uppercase">Duration</label>
                                <select name="duration" required class="bg-slate-950 border border-slate-700 rounded-lg px-2 py-1 text-xs text-white">
                                    <option value="1">1 Year</option>
                                    <option value="2">2 Years</option>
                                    <option value="3">3 Years</option>
                                    <option value="5">5 Years</option>
                                </select>
                            </div>
                            
                            <button type="button" onclick="openModal(this)" data-shop="<%= rs.getString("shop_name") %>" data-nrc="<%= rs.getString("nrc_number") %>" data-phone="<%= rs.getString("phone_number") %>" data-license="<%= rs.getString("business_license") %>" class="px-4 py-2 bg-slate-800 hover:bg-slate-700 rounded-xl text-[11px] font-black text-white uppercase">View</button>
                            <button type="submit" class="bg-indigo-600 hover:bg-indigo-500 text-white px-5 py-2.5 rounded-xl text-[11px] font-black uppercase">Approve</button>
                        </form>
                    </td>
                </tr>
            <% } } catch(Exception e) { e.printStackTrace(); } %>
            </tbody>
        </table>
    </div>

    <h2 class="text-2xl font-black text-white mb-6">Approval History</h2>
    <div class="bg-slate-900 rounded-[2rem] border border-slate-800 overflow-hidden">
        <table class="w-full text-left">
            <thead class="bg-slate-950/50">
                <tr class="text-[11px] font-black text-slate-500 uppercase tracking-widest">
                    <th class="px-8 py-5">Merchant Name</th>
                    <th class="px-8 py-5">NRC / Phone</th>
                    <th class="px-8 py-5">Sign Date</th>
                    <th class="px-8 py-5">End Date</th>
                </tr>
            </thead>
            <tbody class="divide-y divide-slate-800">
            <%
            try(Connection con = DBConnection.getConnection()) {
                String histSql = "SELECT c.*, s.shop_name FROM Contracts c JOIN Sellers s ON c.seller_id = s.seller_id ORDER BY c.sign_date DESC";
                ResultSet hrs = con.createStatement().executeQuery(histSql);
                while(hrs.next()) {
            %>
                <tr class="text-slate-400">
                    <td class="px-8 py-4 font-bold text-white"><%= hrs.getString("shop_name") %></td>
                    <td class="px-8 py-4 text-xs"><%= hrs.getString("nrc_number") %> | <%= hrs.getString("phone_number") %></td>
                    <td class="px-8 py-4 text-xs"><%= hrs.getDate("sign_date") %></td>
                    <td class="px-8 py-4 text-xs text-indigo-400 font-bold"><%= hrs.getDate("end_date") != null ? hrs.getDate("end_date") : "N/A" %></td> 
                </tr>
            <% } } catch(Exception e) { e.printStackTrace(); } %>
            </tbody>
        </table>
    </div>
</div>

<div id="contractModal" class="hidden fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-4">
    <div class="bg-white w-full max-w-lg rounded-[2rem] p-10 text-slate-900">
        <h2 class="text-2xl font-black mb-4">Partnership Details</h2>
        <div class="space-y-4">
            <p><strong>Merchant:</strong> <span id="modalShopName"></span></p>
            <p><strong>NRC:</strong> <span id="modalNRC"></span></p>
            <p><strong>Phone:</strong> <span id="modalPhone"></span></p>
            <p><strong>License:</strong> <span id="modalLicense"></span></p>
        </div>
        <div class="mt-8">
            <button onclick="closeModal()" class="w-full py-3 bg-slate-800 text-white rounded-xl font-bold">Close</button>
        </div>
    </div>
</div>

<script>
    function openModal(btn) {
        document.getElementById('modalShopName').innerText = btn.getAttribute('data-shop');
        document.getElementById('modalNRC').innerText = btn.getAttribute('data-nrc');
        document.getElementById('modalPhone').innerText = btn.getAttribute('data-phone');
        document.getElementById('modalLicense').innerText = btn.getAttribute('data-license');
        document.getElementById('contractModal').classList.remove('hidden');
    }
    function closeModal() { document.getElementById('contractModal').classList.add('hidden'); }
</script>
</body>
</html>