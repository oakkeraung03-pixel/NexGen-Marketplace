<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection"%>
<%
String userEmail = (String) session.getAttribute("userEmail");
String userRole = (String) session.getAttribute("userRole");
if (userEmail == null) {
	response.sendRedirect("wallet_login.jsp?error=Please login first!");
	return;
}
if (userRole != null && userRole.equalsIgnoreCase("admin")) {
	response.sendRedirect("admin_wallet_requests.jsp");
	return;
}

int userId = 0;
String username = "";
double balance = 0.0;
String kpayNumber = "Not Linked";
Connection con = null;
try {
	con = DBConnection.getConnection();
	String userSql = "SELECT u.user_id, u.username, w.balance, w.kpay_number FROM Users u LEFT JOIN Wallets w ON u.user_id = w.user_id WHERE u.email = ?";
	PreparedStatement uPstmt = con.prepareStatement(userSql);
	uPstmt.setString(1, userEmail);
	ResultSet rsUser = uPstmt.executeQuery();
	if (rsUser.next()) {
		userId = rsUser.getInt("user_id");
		username = rsUser.getString("username");
		balance = rsUser.getDouble("balance");
		if (rsUser.getString("kpay_number") != null)
	kpayNumber = rsUser.getString("kpay_number");
	}
	rsUser.close();
	uPstmt.close();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>NexGen Wallet Terminal</title>
<script src="https://cdn.tailwindcss.com"></script>
<script
	src="https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.10.1/html2pdf.bundle.min.js"></script>
<link
	href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;600;700&display=swap"
	rel="stylesheet">
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<style>
body {
	font-family: 'Space Grotesk', sans-serif;
	transition: background 0.3s;
}

.theme-container {
	transition: all 0.3s ease;
}
/* Dark Theme */
.dark .theme-container {
	background: #0f172a;
	color: #e2e8f0;
}

.dark .glass-card {
	background: rgba(30, 41, 59, 0.5);
	border: 1px solid rgba(255, 255, 255, 0.1);
}
/* Light Theme */
.light .theme-container {
	background: #f8fafc;
	color: #1e293b;
}

.light .glass-card {
	background: #ffffff;
	border: 1px solid #e2e8f0;
	box-shadow: 0 4px 6px -1px rgb(0 0 0/ 0.1);
}
</style>
</head>

<body class="dark">
	<div class="theme-container min-h-screen p-4 md:p-10">
		<div class="max-w-6xl mx-auto space-y-8">
			<div class="flex items-center">
				<a href="home.jsp"
					class="flex items-center gap-2 text-slate-400 hover:text-orange-500 transition-all font-bold text-sm">
					<i class="fa-solid fa-arrow-left"></i> Back to Home
				</a>
			</div>
			<div
				class="glass-card p-8 rounded-[2.5rem] flex justify-between items-center">
				<div>
					<h1 class="text-3xl font-black">NexGen Wallet</h1>
					<p class="opacity-60 text-sm">
						Holder:
						<%=username%>
						| <span class="text-orange-500 font-bold">#NG-<%=userId%></span>
					</p>
				</div>
				<div class="flex items-center gap-4">
					<div class="text-right hidden sm:block">
						<p class="text-[10px] uppercase font-bold opacity-50">Balance</p>
						<p class="text-2xl font-black"><%=String.format("%,.2f", balance)%>
							MMK
						</p>
					</div>
					<button onclick="toggleTheme()"
						class="w-12 h-12 rounded-2xl bg-orange-500 text-white shadow-lg">
						<i class="fa-solid fa-circle-half-stroke"></i>
					</button>
				</div>
			</div>

			<div class="flex justify-center">
				<div class="glass-card p-8 rounded-[2.5rem]">
					<h3 class="font-bold mb-6 flex items-center">
						<i class="fas fa-wallet text-orange-500 mr-3"></i> Request Top-Up
					</h3>
					<div
						class="mb-6 p-4 bg-black/5 dark:bg-white/5 rounded-2xl flex items-center justify-between">
						<div>
							<p class="text-[10px] uppercase font-bold opacity-50">Admin
								KBZPay Phone</p>
							<p id="adminPhone" class="text-lg font-black text-orange-500">09670452592</p>
						</div>
						<button onclick="copyToClipboard()"
							class="w-10 h-10 bg-black/10 hover:bg-orange-500 hover:text-white rounded-xl transition-all">
							<i class="fa-regular fa-copy"></i>
						</button>
					</div>

					<script>
    function copyToClipboard() {
        const phone = document.getElementById('adminPhone').innerText;
        navigator.clipboard.writeText(phone).then(() => {
            alert("Admin KBZPay နံပါတ်ကို Copy ကူးပြီးပါပြီ - " + phone);
        });
    }
</script>
					<form action="<%=request.getContextPath()%>/SubmitTopupServlet"
						method="POST" class="space-y-4">
						<input type="number" name="amount" placeholder="Amount (MMK)"
							required
							class="w-full bg-black/10 p-4 rounded-xl border border-black/5 outline-none">
						<input type="text" name="kpay_last_5" maxlength="5"
							placeholder="Last 5 digits" required
							class="w-full bg-black/10 p-4 rounded-xl border border-black/5 outline-none">
						<button
							class="w-full py-4 bg-orange-600 text-white rounded-xl font-black hover:bg-orange-500 transition-all">SUBMIT
							REQUEST</button>
					</form>
				</div>
				<!-- <div class="glass-card p-8 rounded-[2.5rem]">
					<h3 class="font-bold mb-6 flex items-center">
						<i class="fas fa-paper-plane text-orange-500 mr-3"></i> Instant
						Transfer
					</h3>
					<form action="WalletTransferServlet" method="POST"
						class="space-y-4">
						<input type="email" name="recipientEmail"
							placeholder="Recipient Email" required
							class="w-full bg-black/10 p-4 rounded-xl border border-black/5 outline-none">
						<input type="number" name="transferAmount"
							placeholder="Amount (MMK)" required
							class="w-full bg-black/10 p-4 rounded-xl border border-black/5 outline-none">
						<button
							class="w-full py-4 bg-orange-600 text-white rounded-xl font-black hover:bg-orange-500 transition-all">EXECUTE
							WIRE</button>
					</form>
 -->				<!-- </div>
 -->			</div>

			<div class="glass-card rounded-[2.5rem] overflow-hidden">
				<table class="w-full text-sm">
					<thead>
						<tr class="opacity-50 uppercase text-[10px] text-left">
							<th class="p-6">Ref</th>
							<th class="p-6">Category</th>
							<th class="p-6">Amount</th>
							<th class="p-6">Status</th>
							<th class="p-6 text-center">Receipt</th>
						</tr>
					</thead>
					<tbody>
						<%
						String sql = "SELECT 'TOPUP' as st, request_id as id, amount, status, created_at as tx FROM TopupRequests WHERE user_id = ? UNION ALL SELECT 'TRANSFER', trans_id, amount, status, timestamp FROM Transactions WHERE userid = ? ORDER BY tx DESC";
						PreparedStatement pstmt = con.prepareStatement(sql);
						pstmt.setInt(1, userId);
						pstmt.setInt(2, userId);
						ResultSet rs = pstmt.executeQuery();
						while (rs.next()) {
							String ref = rs.getString(1).substring(0, 2) + "-" + rs.getInt(2);
						%>
						<tr class="border-t border-black/5 dark:border-white/5">
							<td class="p-6 font-mono text-orange-500 font-bold">#<%=ref%></td>
							<td class="p-6"><%=rs.getString(1)%></td>
							<td class="p-6 font-bold"><%=String.format("%,.2f", rs.getDouble(3))%></td>
							<td class="p-6"><span
								class="bg-orange-500/10 text-orange-600 px-3 py-1 rounded-lg text-[10px] font-bold"><%=rs.getString(4)%></span></td>
							<td class="p-6 text-center">
								<button
									onclick="openReceipt('<%=ref%>', '<%=rs.getString(1)%>', '<%=rs.getDouble(3)%>', '<%=rs.getString(4)%>', 'KPay Last 5: 57015', '<%=rs.getString(5)%>')"
									class="px-4 py-2 bg-black/10 hover:bg-orange-500 hover:text-white rounded-xl transition-all font-bold text-xs">
									View</button>
							</td>
						</tr>
						<%
						}
						rs.close();
						pstmt.close();
						%>
					</tbody>
				</table>
			</div>
		</div>
	</div>

	<div id="receiptModal"
		class="fixed inset-0 z-50 hidden bg-black/80 backdrop-blur-md flex items-center justify-center p-4">
		<div id="receiptCard"
			class="bg-white p-8 rounded-[2rem] w-full max-w-sm text-center border border-slate-200 shadow-2xl">
			<div class="mb-4">
				<div class="w-12 h-12 bg-slate-100 rounded-full mx-auto mb-2"></div>
				<h2 class="font-bold text-lg text-slate-900">NEXGEN MARKETPLACE</h2>
				<p class="text-[10px] text-slate-500">Ecosystem Official Receipt</p>
			</div>

			<div class="my-6">
				<p class="text-[10px] uppercase opacity-50 font-bold text-slate-900">Transaction
					Value</p>
				<p id="modalAmt" class="text-3xl font-black text-slate-900"></p>
				<p class="text-sm text-slate-900">MMK</p>
			</div>

			<div
				class="space-y-3 text-left border-t border-b border-slate-200 py-4 mb-6 text-sm text-slate-900">
				<div class="flex justify-between">
					<span class="opacity-60">Reference ID:</span> <span id="modalRef"
						class="font-bold"></span>
				</div>
				<div class="flex justify-between">
					<span class="opacity-60">Operation:</span> <span id="modalCat"
						class="font-bold"></span>
				</div>
				<div class="flex justify-between">
					<span class="opacity-60">Log Details:</span> <span id="modalLog"
						class="font-bold"></span>
				</div>
				<div class="flex justify-between">
					<span class="opacity-60">Date:</span> <span id="modalDate"
						class="font-bold text-[10px]"></span>
				</div>
				<div class="flex justify-between items-center">
					<span class="opacity-60">Audit Status:</span> <span
						id="modalStatus"
						class="px-2 py-0.5 rounded-lg text-[10px] font-bold bg-orange-100 text-orange-600"></span>
				</div>
			</div>

			<button onclick="downloadPDF()"
				class="w-full py-3 bg-orange-600 text-white rounded-xl font-bold mb-2 hover:bg-orange-700 transition-all">Download
				PDF Receipt</button>
			<button onclick="closeReceipt()"
				class="w-full py-2 opacity-50 text-xs hover:underline text-slate-900">Dismiss</button>
		</div>
	</div>

	<script>
		function toggleTheme() {
			document.body.classList.toggle('dark');
			document.body.classList.toggle('light');
		}
		function openReceipt(ref, cat, amt, status, log, date) {
			document.getElementById('modalRef').innerText = "#" + ref;
			document.getElementById('modalAmt').innerText = parseFloat(amt)
					.toLocaleString(undefined, {
						minimumFractionDigits : 2
					});
			document.getElementById('modalCat').innerText = cat;
			document.getElementById('modalLog').innerText = log;
			document.getElementById('modalDate').innerText = date;
			document.getElementById('modalStatus').innerText = status;
			document.getElementById('receiptModal').classList.remove('hidden');
		}

		// ကျန်တဲ့ function များ မူလအတိုင်းထားပါ
		function closeReceipt() {
			document.getElementById('receiptModal').classList.add('hidden');
		}
		function downloadPDF() {
			html2pdf().from(document.getElementById('receiptCard')).set({
				margin : 1,
				filename : 'Receipt.pdf',
				html2canvas : {
					scale : 2
				}
			}).save();
		}
		
	</script>
</body>
</html>
<%
} catch (Exception e) {
out.println(e.getMessage());
} finally {
if (con != null)
	con.close();
}
%>