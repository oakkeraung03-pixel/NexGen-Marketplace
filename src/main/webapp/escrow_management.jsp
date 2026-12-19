<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page
	import="java.util.List, com.nexgen.model.Order, com.dao.escrowDAO"%>
<%
String userRole = (String) session.getAttribute("userRole");
if (!"admin".equalsIgnoreCase(userRole)) {
	response.sendRedirect("login.jsp");
	return;
}

escrowDAO dao = new escrowDAO();
List<Order> orders = dao.getPendingEscrowOrders();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Escrow Admin | NexGen</title>
<script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen p-6">
	<div class="max-w-6xl mx-auto">
		<header class="flex justify-between items-center mb-8">
			<h1 class="text-3xl font-extrabold text-gray-800">Escrow
				Management</h1>
			<span
				class="text-sm bg-blue-100 text-blue-700 px-4 py-1 rounded-full font-bold">Admin
				Portal</span>
		</header>

		<div
			class="bg-white rounded-3xl shadow-lg border border-gray-200 overflow-hidden">
			<table class="w-full text-left border-collapse">
				<thead class="bg-gray-50 border-b border-gray-200">
					<tr
						class="text-[11px] font-black uppercase tracking-widest text-gray-400">
						<th class="px-8 py-5">Order Reference</th>
						<th class="px-8 py-5">Shipping Status</th>
						<th class="px-8 py-5">Payment Status</th>
						<th class="px-8 py-5 text-right">Escrow Actions</th>
					</tr>
				</thead>
				<tbody class="divide-y divide-gray-50">
					<%
					if (orders == null || orders.isEmpty()) {
					%>
					<tr>
						<td colspan="4"
							class="text-center py-20 text-gray-400 font-medium">No
							pending transactions found.</td>
					</tr>
					<%
					} else {
					for (Order o : orders) {
						String sS = o.getShippingInfoStatus();
						String pS = o.getPaymentStatus();
						String oS = o.getOrderStatus();
					%>
					<tr class="hover:bg-blue-50/50 transition-all duration-200">
						<td class="px-8 py-6 font-mono font-bold text-gray-700">#ORD-<%=o.getOrderId()%></td>
						<td class="px-8 py-6"><span
							class="px-3 py-1 rounded-lg text-[10px] font-bold <%="Sent".equals(sS) ? "bg-green-100 text-green-700" : "bg-amber-100 text-amber-700"%>">
								<%=sS != null ? sS.replace("_", " ") : "N/A"%>
						</span></td>
						<td class="px-8 py-6"><span
							class="px-3 py-1 rounded-lg text-[10px] font-bold <%="Released".equals(pS) ? "bg-green-100 text-green-700" : "bg-indigo-100 text-indigo-700"%>">
								<%=pS != null ? pS.replace("_", " ") : "N/A"%>
						</span></td>
						<td class="px-8 py-6 text-right">
							<div class="flex justify-end gap-2">
								<%
								if ("Pending_Shipping".equals(sS)) {
								%>
								<form action="UpdateShippingStatusServlet" method="POST">
									<input type="hidden" name="orderId"
										value="<%=o.getOrderId()%>">
									<button
										class="bg-orange-500 hover:bg-orange-600 text-white text-[10px] font-black px-4 py-2 rounded-xl transition-transform active:scale-95">SEND
										INFO</button>
								</form>
								<%
								} else if ("Sent".equals(sS)
								        && "Held_Payment".equals(pS)
								        && "Delivered".equals(oS)) {
								%>
								<form action="ReleasePaymentServlet" method="POST"
									onsubmit="return confirm('ငွေလွှဲပေးရန် အတည်ပြုပါသလား?')">
									<input type="hidden" name="orderId"
										value="<%=o.getOrderId()%>">
									<button
										class="bg-blue-600 hover:bg-blue-700 text-white text-[10px] font-black px-4 py-2 rounded-xl transition-transform active:scale-95">RELEASE
										PAYMENT</button>
								</form>
								<%
								} else if ("Sent".equals(sS) && "Held_Payment".equals(pS)) {
								%>
								<button disabled
									class="bg-gray-300 text-gray-500 text-[10px] font-black px-4 py-2 rounded-xl cursor-not-allowed">
									WAITING CUSTOMER APPROVAL</button>
								<%
								}
								%>
							</div>
						</td>
					</tr>
					<%
					}
					}
					%>
				</tbody>
			</table>
		</div>
	</div>
</body>
</html>