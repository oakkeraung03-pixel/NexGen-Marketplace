<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>
<%
    // ==================== [ 🛑 1. ADMIN SECURITY CHECK ] ===================
    String userEmail = (String) session.getAttribute("userEmail");
    String userRole = (String) session.getAttribute("userRole");

    if (userEmail == null || userRole == null || !userRole.equalsIgnoreCase("admin")) {
        response.sendRedirect("wallet_login.jsp?error=Unauthorized Access! Admin Role Only.");
        return;
    }

    Connection con = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    // Quick Metrics Variable များ
    int pendingCount = 0;
    double totalPendingAmount = 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>NexGen Admin - Wallet Request Center</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght=400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>

    <style>
        body { font-family: 'Space Grotesk', sans-serif; }
        
        /* 🛑 Canvas Engine ထဲမှာ အရောင်တွေ ကန်းပြီး အမည်းတုံးကြီး မဖြစ်စေဖို့ Anti-Blackout Fixes */
        .pdf-text-white { color: #ffffff !important; }
        .pdf-text-muted { color: #94a3b8 !important; }
        .pdf-text-purple { color: #a855f7 !important; }
        .pdf-bg-dark { background-color: #0f172a !important; }
    </style>
</head>
<body class="bg-[radial-gradient(ellipse_at_top_right,_var(--tw-gradient-stops))] from-slate-950 via-slate-900 to-black text-slate-200 min-h-screen p-4 md:p-10 relative overflow-x-hidden">

    <div class="absolute top-[-20%] right-[-10%] w-[500px] h-[500px] bg-purple-500/5 rounded-full blur-[120px] pointer-events-none"></div>
    <div class="absolute bottom-[-10%] left-[-10%] w-[400px] h-[400px] bg-blue-500/5 rounded-full blur-[100px] pointer-events-none"></div>

    <div class="max-w-6xl mx-auto space-y-8 relative z-10">
        
        <div class="relative overflow-hidden bg-gradient-to-br from-purple-900/20 via-slate-900/40 to-indigo-900/30 backdrop-blur-xl border border-white/10 rounded-[2.5rem] p-6 md:p-8 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-4 shadow-2xl">
            <div>
                <div class="flex items-center gap-2">
                    <span class="w-2 h-2 rounded-full bg-purple-500 animate-ping"></span>
                    <span class="px-3 py-0.5 bg-purple-500/10 border border-purple-500/30 text-purple-400 rounded-full text-[10px] font-black uppercase tracking-widest">
                        Core System Loop
                    </span>
                </div>
                <h1 class="text-2xl md:text-3xl font-bold tracking-tight text-white mt-2 uppercase">Financial Audit Terminal</h1>
                <p class="text-xs text-slate-400 mt-1">Root Authority: <span class="text-purple-400 font-mono font-bold"><%= userEmail %></span></p>
            </div>
            <div class="flex flex-col sm:flex-row gap-3 w-full sm:w-auto">
                <a href="#admin-wire-terminal" class="bg-purple-600/20 hover:bg-purple-600/30 border border-purple-500/30 px-5 py-3 rounded-2xl text-xs font-bold transition-all text-center text-purple-300 flex items-center justify-center gap-2">
                    <i class="fas fa-paper-plane"></i> Instant Transfer Form
                </a>
                <a href="admin.jsp" class="bg-white/5 hover:bg-white/10 border border-white/10 px-5 py-3 rounded-2xl text-xs font-bold transition-all text-center flex items-center justify-center gap-2 shadow-lg">
                    <i class="fas fa-grid-2-bars text-slate-400"></i> Main Dashboard
                </a>
            </div>
        </div>

        <%-- System Operation Notifications --%>
        <% if(request.getParameter("success") != null) { %>
            <div class="p-4 bg-emerald-500/10 border border-emerald-500/20 text-emerald-400 rounded-2xl font-bold text-xs flex items-center gap-2">
                <i class="fas fa-circle-check text-base"></i> Real-time Sync: <%= request.getParameter("success") %>
            </div>
        <% } %>
        <% if(request.getParameter("error") != null) { %>
            <div class="p-4 bg-rose-500/10 border border-rose-500/20 text-rose-400 rounded-2xl font-bold text-xs flex items-center gap-2">
                <i class="fas fa-circle-exclamation text-base"></i> Error Caught: <%= request.getParameter("error") %>
            </div>
        <% } %>

        <%
            // Pre-fetch counts for Real-time Metric Cards
            try {
                con = DBConnection.getConnection();
                String countSql = "SELECT COUNT(*), SUM(amount) FROM TopupRequests WHERE status = 'Pending'";
                Statement stmt = con.createStatement();
                ResultSet rsCount = stmt.executeQuery(countSql);
                if(rsCount.next()) {
                    pendingCount = rsCount.getInt(1);
                    totalPendingAmount = rsCount.getDouble(2);
                }
                rsCount.close();
                stmt.close();
            } catch(Exception e) { e.printStackTrace(); }
        %>

        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div class="bg-slate-900/40 backdrop-blur-md border border-white/5 p-6 rounded-3xl flex items-center justify-between shadow-xl">
                <div>
                    <span class="text-[10px] font-black text-slate-400 uppercase tracking-widest block">Pending Queue</span>
                    <span class="text-3xl font-bold text-white mt-1 block font-mono"><%= pendingCount %> <span class="text-xs text-amber-400 font-sans font-semibold">Tickets</span></span>
                </div>
                <div class="w-12 h-12 rounded-2xl bg-amber-500/10 border border-amber-500/20 flex items-center justify-center text-amber-400 text-lg">
                    <i class="fas fa-hourglass-half"></i>
                </div>
            </div>
            <div class="bg-slate-900/40 backdrop-blur-md border border-white/5 p-6 rounded-3xl flex items-center justify-between shadow-xl">
                <div>
                    <span class="text-[10px] font-black text-slate-400 uppercase tracking-widest block">Volume Awaiting Audit</span>
                    <span class="text-3xl font-bold text-emerald-400 mt-1 block font-mono"><%= String.format("%,.2f", totalPendingAmount) %> <span class="text-xs text-slate-500 font-sans font-medium">MMK</span></span>
                </div>
                <div class="w-12 h-12 rounded-2xl bg-emerald-500/10 border border-emerald-500/20 flex items-center justify-center text-emerald-400 text-lg">
                    <i class="fas fa-coins"></i>
                </div>
            </div>
        </div>

        <div class="bg-slate-900/20 backdrop-blur-xl border border-white/5 rounded-[2.5rem] overflow-hidden shadow-2xl">
            <div class="p-6 bg-white/[0.02] border-b border-white/5 flex justify-between items-center">
                <div>
                    <h3 class="font-bold text-sm uppercase tracking-wider text-white">Merchant Pending Top-Up Approvals</h3>
                    <p class="text-xs text-slate-400 mt-0.5">Sellers များနှင့် Customers များထံမှ တက်လာသော ငွေသွင်းတောင်းဆိုမှုများအား စစ်ဆေးအတည်ပြုရန်နေရာ။</p>
                </div>
                <span class="px-2.5 py-1 bg-white/5 rounded-lg text-[10px] font-mono text-purple-400 font-bold border border-white/5">DB_LINKED</span>
            </div>
            
            <div class="overflow-x-auto">
                <table class="w-full text-left border-collapse">
                    <thead>
                        <tr class="bg-slate-950/80 text-[10px] font-black text-slate-400 uppercase tracking-widest border-b border-white/5">
                            <th class="p-5">Request ID</th>
                            <th class="p-5">User Identity</th>
                            <th class="p-5">System Role</th>
                            <th class="p-5">Deposit Amount</th>
                            <th class="p-5">KPay Ref (5 Digits)</th>
                            <th class="p-5">Transaction Date</th> 
                            <th class="p-5">Current Status</th>
                            <th class="p-5 text-center">Action Framework</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-white/5 text-xs font-medium text-slate-300">
                        <%
                            try {
                                if(con == null || con.isClosed()) {
                                    con = DBConnection.getConnection();
                                }
                                
                                String sql = "SELECT tr.request_id, tr.amount, tr.kpay_last_5, tr.status, tr.created_at, u.email, u.role " +
                                             "FROM TopupRequests tr JOIN Users u ON tr.user_id = u.user_id " +
                                             "WHERE tr.status = 'Pending' ORDER BY tr.request_id DESC";
                                pstmt = con.prepareStatement(sql);
                                rs = pstmt.executeQuery();
                                boolean hasRequests = false;
                                
                                while(rs.next()) {
                                    hasRequests = true;
                                    int reqId = rs.getInt("request_id");
                                    String email = rs.getString("email");
                                    String role = rs.getString("role");
                                    double amount = rs.getDouble("amount");
                                    String kpay5 = rs.getString("kpay_last_5");
                                    java.sql.Timestamp createdAt = rs.getTimestamp("created_at");
                                    
                                    String formattedDate = createdAt != null ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(createdAt) : "N/A";
                                    String formattedAmount = String.format("%,.2f", amount);
                        %>
                                <tr class="hover:bg-white/[0.02] transition-all duration-150">
                                    <td class="p-5 font-mono text-purple-400 font-bold">#REQ-<%= reqId %></td>
                                    <td class="p-5">
                                        <span class="block text-slate-200 font-semibold text-sm"><%= email %></span>
                                    </td>
                                    <td class="p-5">
                                        <span class="px-2.5 py-0.5 text-[9px] font-black uppercase rounded-md <%= role.equalsIgnoreCase("seller") ? "bg-indigo-500/10 text-indigo-400 border border-indigo-500/20" : "bg-slate-800 text-slate-400 border border-white/5" %>">
                                            <%= role %>
                                        </span>
                                    </td>
                                    <td class="p-5 text-emerald-400 font-bold text-sm font-mono">
                                        <%= formattedAmount %> <span class="text-[10px] font-sans font-medium text-slate-500">MMK</span>
                                    </td>
                                    <td class="p-5 font-mono tracking-[0.2em] text-slate-200 font-bold">
                                        <span class="bg-white/[0.04] px-3 py-1.5 rounded-xl border border-white/5"><%= kpay5 %></span>
                                    </td>
                                    <td class="p-5 font-mono text-slate-400"><%= formattedDate %></td>
                                    <td class="p-5">
                                        <span class="px-2.5 py-1 text-[10px] font-bold rounded-lg bg-amber-500/10 text-amber-400 border border-amber-500/20 inline-flex items-center gap-1.5">
                                            <span class="w-1.5 h-1.5 rounded-full bg-amber-400 animate-pulse"></span> Pending
                                        </span>
                                    </td>
                                    <td class="p-5 text-center flex justify-center items-center gap-2">
                                        <form action="ApproveTopupServlet" method="POST" class="inline">
                                            <input type="hidden" name="request_id" value="<%= reqId %>">
                                            <button type="submit" class="bg-gradient-to-r from-emerald-600 to-teal-600 hover:from-emerald-500 hover:to-teal-500 text-white font-black px-4 py-2 rounded-xl transition-all shadow-md text-[10px] uppercase tracking-wider flex items-center gap-1">
                                                <i class="fa-solid fa-check-double"></i> Approve
                                            </button>
                                        </form>
                                        
                                        <button onclick="openAdminReceipt('REQ-<%= reqId %>', 'Topup Request', '<%= formattedAmount %>', 'KPay Last 5: <%= kpay5 %> (<%= email %>)', '<%= formattedDate %>', 'Success')"
                                                type="button" class="bg-white/5 hover:bg-purple-500/20 hover:text-purple-400 border border-white/10 text-slate-300 px-3 py-2 rounded-xl text-[10px] font-bold font-sans transition-all flex items-center gap-1">
                                            <i class="fa-solid fa-receipt"></i> Voucher
                                        </button>
                                    </td>
                                </tr>
                        <%
                                }
                                if(!hasRequests) {
                        %>
                                <tr>
                                    <td colspan="8" class="p-16 text-center text-slate-500 font-medium">
                                        <div class="flex flex-col items-center justify-center opacity-40">
                                            <i class="fas fa-boxes-stacked text-3xl mb-3"></i>
                                            <span>All clear! No pending merchant transaction audits found.</span>
                                        </div>
                                    </td>
                                </tr>
                        <%
                                }
                            } catch(Exception e) { 
                                out.println("<tr><td colspan='8' class='p-5 text-rose-400'>Error loading logs: " + e.getMessage() + "</td></tr>");
                            } finally { 
                                if(rs != null) try { rs.close(); } catch(Exception e){}
                                if(pstmt != null) try { pstmt.close(); } catch(Exception e){}
                            }
                        %>
                    </tbody>
                </table>
            </div>
        </div>

       <!--  <div id="admin-wire-terminal" class="bg-gradient-to-b from-slate-900/60 to-slate-950/40 backdrop-blur-xl border border-purple-500/20 rounded-[2.5rem] p-6 md:p-8 shadow-2xl">
            <div class="flex items-center gap-3 mb-6 border-b border-white/5 pb-4">
                <div class="w-10 h-10 rounded-xl bg-purple-500/10 border border-purple-500/30 flex items-center justify-center text-purple-400">
                    <i class="fas fa-paper-plane"></i>
                </div>
                <div>
                    <h3 class="font-bold text-base text-white uppercase tracking-wide">Admin Direct Wire Terminal</h3>
                    <p class="text-xs text-slate-400 mt-0.5">Admin บက်မှ User/Seller များထံသို့ Ngwe တိုက်ရိုက်လွှဲပေးရန် သို့မဟုတ် Balance ညှိပေးရန် နေရာ။</p>
                </div>
            </div>

            <form action="AdminTransferServlet" method="POST" class="grid grid-cols-1 md:grid-cols-3 gap-5 items-end" onsubmit="return confirm('သတ်မှတ်ထားသော အကောင့်ထဲသို့ ငွေပမာဏ တိုက်ရိုက်လွှဲပြောင်းရန် သေချာပါသလား?');">
                <div class="space-y-2">
                    <label class="block text-[10px] font-black uppercase tracking-widest text-slate-400">Target User Email</label>
                    <div class="relative">
                        <span class="absolute inset-y-0 left-0 flex items-center pl-4 text-slate-500">
                            <i class="fas fa-envelope text-xs"></i>
                        </span>
                        <input type="email" name="target_email" required
                               class="w-full bg-black/40 border border-white/10 rounded-xl py-3.5 pl-10 pr-4 text-xs font-bold text-white focus:outline-none focus:border-purple-500 transition-all font-sans placeholder-slate-600"
                               placeholder="user@gmail.com">
                    </div>
                </div>

                <div class="space-y-2">
                    <label class="block text-[10px] font-black uppercase tracking-widest text-slate-400">Amount (MMK)</label>
                    <div class="relative">
                        <span class="absolute inset-y-0 left-0 flex items-center pl-4 text-emerald-500 font-bold font-mono text-xs"> Ks </span>
                        <input type="number" name="transfer_amount" min="1" step="0.01" required
                               class="w-full bg-black/40 border border-white/10 rounded-xl py-3.5 pl-10 pr-4 text-xs font-bold text-emerald-400 focus:outline-none focus:border-purple-500 transition-all font-mono placeholder-slate-600"
                               placeholder="0.00">
                    </div>
                </div> -->

                <!-- <div>
                    <button type="submit" 
                            class="w-full bg-gradient-to-r from-purple-600 to-indigo-600 hover:from-purple-500 hover:to-indigo-500 text-white font-black py-3.5 px-6 rounded-xl transition-all shadow-lg shadow-purple-900/40 text-[11px] uppercase tracking-widest flex items-center justify-center gap-2 h-[48px]">
                        <i class="fas fa-bolt text-xs"></i> Execute Instant Wire
                    </button>
                </div>
            </form>
        </div>
 -->
    </div>

    <div id="receiptModal" class="fixed inset-0 z-50 hidden bg-black/80 backdrop-blur-md flex items-center justify-center p-4 transition-all duration-300 opacity-0">
        
        <div id="receiptCard" class="pdf-bg-dark bg-gradient-to-b from-slate-900 to-slate-950 border border-white/10 rounded-[2rem] w-full max-w-sm overflow-hidden shadow-2xl relative transform scale-95 transition-all duration-300 p-6 space-y-6">
            
            <%-- Top Header Strip --%>
            <div class="text-center pb-4 border-b border-white/5 relative">
                <div class="w-12 h-12 bg-purple-500/10 border border-purple-500/20 rounded-full flex items-center justify-center mx-auto text-purple-400 text-lg mb-2">
                    <i class="fa-solid fa-shield-halved"></i>
                </div>
                <h4 class="font-black tracking-widest text-xs uppercase text-slate-400 pdf-text-muted">NexGen Marketplace</h4>
                <p class="text-[10px] font-mono text-purple-400 font-bold mt-0.5 pdf-text-purple">Admin Audit Voucher</p>
                
                <button onclick="closeAdminReceipt()" data-html2pdf-ignore="true" class="absolute -top-2 right-0 text-slate-500 hover:text-white transition-all text-sm">
                    <i class="fa-solid fa-xmark"></i>
                </button>
            </div>

            <%-- Amount Display --%>
            <div class="text-center space-y-1">
                <span class="text-[10px] font-black uppercase tracking-widest text-slate-500 block pdf-text-muted">Audited Value</span>
                <span id="rcpAmount" class="text-3xl font-bold tracking-tight font-mono text-white pdf-text-white">0.00</span>
                <span class="text-xs font-bold text-slate-400 block font-mono pdf-text-muted">MMK</span>
            </div>

            <%-- Metadata Core Grid --%>
            <div class="space-y-3 bg-black/30 border border-white/5 rounded-2xl p-4 text-xs font-medium">
                <div class="flex justify-between items-center">
                    <span class="text-slate-500 pdf-text-muted">Reference ID:</span>
                    <span id="rcpRef" class="font-mono font-bold text-purple-400 pdf-text-purple">#REQ-0000</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-slate-500 pdf-text-muted">Audit Category:</span>
                    <span id="rcpCategory" class="font-bold text-slate-200 pdf-text-white">Topup Request</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-slate-500 pdf-text-muted">Target Identity:</span>
                    <span id="rcpDetail" class="font-mono text-slate-300 font-semibold pdf-text-white">Loading...</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-slate-500 pdf-text-muted">Transaction Date:</span>
                    <span id="rcpDate" class="font-mono text-slate-400 pdf-text-muted">2026-05-19 00:00:00</span>
                </div>
                <div class="flex justify-between items-center pt-2 border-t border-white/5">
                    <span class="text-slate-500 pdf-text-muted">Audit Status:</span>
                    <span id="rcpStatus" class="font-bold">Approved</span>
                </div>
            </div>

            <%-- Interactive Actions Control Box (PDF ထဲတွင် ဖျောက်ထားမည်) --%>
            <div data-html2pdf-ignore="true" class="space-y-2 pt-2">
                <button onclick="downloadAdminReceiptPDF()" type="button" class="w-full bg-purple-600 hover:bg-purple-500 text-white font-bold py-3 px-4 rounded-xl text-xs tracking-wide transition-all shadow-lg shadow-purple-600/20 flex items-center justify-center gap-2">
                    <i class="fa-solid fa-file-pdf"></i> Download PDF Voucher
                </button>
                <button onclick="closeAdminReceipt()" type="button" class="w-full bg-white/5 hover:bg-white/10 border border-white/10 font-bold py-2.5 px-4 rounded-xl text-xs text-slate-400 tracking-wide transition-all">
                    Dismiss
                </button>
            </div>
            
            <%-- Cryptographic Security Footer --%>
            <div class="text-center pt-2 border-t border-white/5">
                <p class="text-[8px] font-mono text-slate-600 pdf-text-muted">Root Audit Verified // NexGen Core Matrix.</p>
            </div>
        </div>
    </div>

    <script>
        function openAdminReceipt(ref, cat, amt, detail, date, status) {
            const modal = document.getElementById('receiptModal');
            const modalContent = document.getElementById('receiptCard');

            // Data Mapping Entry
            document.getElementById('rcpRef').innerText = "#" + ref;
            document.getElementById('rcpCategory').innerText = cat;
            document.getElementById('rcpAmount').innerText = amt; 
            document.getElementById('rcpDetail').innerText = detail;
            document.getElementById('rcpDate').innerText = date;
            
            // Status Badges Dynamic Style
            const statusBox = document.getElementById('rcpStatus');
            statusBox.innerText = status;
            statusBox.className = "font-bold text-[11px] px-2.5 py-0.5 rounded-md";

            if (status.toLowerCase() === 'success' || status.toLowerCase() === 'approved') {
                statusBox.classList.add('bg-emerald-500/10', 'text-emerald-400', 'border', 'border-emerald-500/20');
            } else {
                statusBox.classList.add('bg-amber-500/10', 'text-amber-400', 'border', 'border-amber-500/20');
            }

            // Screen Activation Trigger
            modal.classList.remove('hidden');
            setTimeout(() => {
                modal.classList.remove('opacity-0');
                modalContent.classList.remove('scale-95');
            }, 10);
        }

        function closeAdminReceipt() {
            const modal = document.getElementById('receiptModal');
            const modalContent = document.getElementById('receiptCard');

            modal.classList.add('opacity-0');
            modalContent.classList.add('scale-95');
            setTimeout(() => {
                modal.classList.add('hidden');
            }, 300);
        }

        // 🎯 High-Fidelity PDF Export Engine (Anti-Blackout System)
        function downloadAdminReceiptPDF() {
            const element = document.getElementById('receiptCard');
            const referenceId = document.getElementById('rcpRef').innerText.replace('#', '');

            const opt = {
                margin:       [0.5, 0.5, 0.5, 0.5],
                filename:     'NexGen_Admin_Voucher_' + referenceId + '.pdf',
                image:        { type: 'jpeg', quality: 1.0 },
                html2canvas:  { 
                    scale: 3,                 // စာသားတွေ မဝါးသွားအောင် High Resolution မြှင့်တင်ခြင်း
                    useCORS: true, 
                    backgroundColor: '#0f172a', // Solid Dark Theme ဖြင့် အတင်းချုပ်ပြီး ဆွဲထုတ်ခြင်း
                    letterRendering: true,
                    scrollX: 0,
                    scrollY: 0
                },
                jsPDF:        { unit: 'in', format: 'letter', orientation: 'portrait' }
            };

            html2pdf().set(opt).from(element).save();
        }

        // Modal အပြင်ဘက်ကို ကလစ်နှိပ်ရင် အလိုအလျောက် ပိတ်ပေးမည့် စနစ်
        window.onclick = function(event) {
            const modal = document.getElementById('receiptModal');
            if (event.target === modal) {
                closeAdminReceipt();
            }
        }
    </script>

</body>
</html>
<%
    // Final safe clean up
    if(con != null) { try { con.close(); } catch(Exception e){} }
%>