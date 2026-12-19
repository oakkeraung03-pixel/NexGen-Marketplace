<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>
<!DOCTYPE html>
<html>
<head>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
</head>
<body class="bg-gray-950 text-gray-100 p-6">

<%
Integer sId = (Integer) session.getAttribute("userId");

/* Monthly Revenue Data */
String monthlySalesData = "[0,0,0,0,0,0,0,0,0,0,0,0]";
if(sId != null){
    double[] sales = new double[12];
    try(Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT MONTH(o.created_at) AS month_no, SUM(oi.quantity * oi.unit_price) AS revenue " +
            "FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id " +
            "JOIN Products p ON oi.product_id = p.product_id " +
            "WHERE p.seller_id = ? GROUP BY MONTH(o.created_at)"
        )){
        ps.setInt(1, sId);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
            int month = rs.getInt("month_no");
            sales[month-1] = rs.getDouble("revenue");
        }
        StringBuilder sb = new StringBuilder("[");
        for(int i=0;i<sales.length;i++){
            sb.append(sales[i]).append(i < sales.length-1 ? "," : "");
        }
        sb.append("]");
        monthlySalesData = sb.toString();
    } catch(Exception e){ e.printStackTrace(); }
}

/* Product Stock Data */
String stockLabels = "[]";
String stockValues = "[]";
if(sId != null){
    try(Connection conn = DBConnection.getConnection();
        PreparedStatement ps = conn.prepareStatement(
            "SELECT name, stock_quantity FROM Products WHERE seller_id = ? ORDER BY stock_quantity DESC LIMIT 5"
        )){
        ps.setInt(1, sId);
        ResultSet rs = ps.executeQuery();
        StringBuilder labels = new StringBuilder("[");
        StringBuilder values = new StringBuilder("[");
        boolean first = true;
        while(rs.next()){
            if(!first){ labels.append(","); values.append(","); }
            labels.append("'").append(rs.getString("name")).append("'");
            values.append(rs.getInt("stock_quantity"));
            first = false;
        }
        labels.append("]");
        values.append("]");
        stockLabels = labels.toString();
        stockValues = values.toString();
    } catch(Exception e){ e.printStackTrace(); }
}
%>

<div class="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
    <div class="bg-gray-900 p-6 rounded-3xl border border-gray-800 shadow-xl">
        <h2 class="text-white font-bold mb-6">Monthly Revenue</h2>
        <canvas id="salesChart"></canvas>
    </div>
    <div class="bg-gray-900 p-6 rounded-3xl border border-gray-800 shadow-xl">
        <h2 class="text-white font-bold mb-6">Product Stock Levels</h2>
        <canvas id="stockChart"></canvas>
    </div>
</div>

<div class="bg-gray-900 p-6 rounded-3xl border border-gray-800 shadow-xl">
    <h2 class="text-xl font-black mb-6 text-white flex items-center">
        <span class="mr-2">💰</span> Sales & Payment History
    </h2>
    <div class="overflow-x-auto">
        <table class="w-full text-left border-collapse">
            <thead>
                <tr class="text-xs uppercase text-gray-500 border-b border-gray-800">
                    <th class="pb-4">Order Details</th>
                    <th class="pb-4">Status</th>
                    <th class="pb-4 text-right">Amount</th>
                </tr>
            </thead>
            <tbody class="text-sm">
            <%
            if (sId != null) {
                try (Connection conn = DBConnection.getConnection();
                     PreparedStatement ps = conn.prepareStatement(
                        "SELECT o.order_id, o.total_amount, o.escrow_status, p.name, oi.quantity, c.shipping_address, c.phone_number " +
                        "FROM Orders o JOIN Order_Items oi ON o.order_id = oi.order_id " +
                        "JOIN Products p ON oi.product_id = p.product_id " +
                        "JOIN Customers c ON o.customer_id = c.customer_id " +
                        "WHERE p.seller_id = ? ORDER BY o.order_id DESC"
                     )) {
                    ps.setInt(1, sId);
                    ResultSet rs = ps.executeQuery();
                    while(rs.next()){
            %>
                <tr class="border-b border-gray-800 hover:bg-gray-800/50 transition-colors">
                    <td class="py-4">
                        <div class="font-mono text-blue-400 font-bold">#ORD-<%= rs.getInt("order_id") %></div>
                        <div class="text-xs text-gray-400 mt-1"><%= rs.getString("name") %> (x<%= rs.getInt("quantity") %>)</div>
                        <div class="text-[10px] text-yellow-600 mt-2 border-t border-gray-800 pt-1">
                            📍 <%= rs.getString("shipping_address") %> | 📞 <%= rs.getString("phone_number") %>
                        </div>
                    </td>
                    <td class="py-4">
                        <% String status = rs.getString("escrow_status"); %>
                        <span class="px-3 py-1 rounded text-[10px] font-bold uppercase <%= "Released_to_Seller".equals(status) ? "bg-green-900/30 text-green-400" : "bg-yellow-900/30 text-yellow-400" %>">
                            <%= "Released_to_Seller".equals(status) ? "Paid" : "Pending" %>
                        </span>
                    </td>
                    <td class="py-4 text-right text-gray-200 font-bold"><%= String.format("%,.0f", rs.getDouble("total_amount")) %> MMK</td>
                </tr>
            <%
                    }
                } catch(Exception e){ e.printStackTrace(); }
            }
            %>
            </tbody>
        </table>
    </div>
</div>

<script>
    // Revenue Chart
    new Chart(document.getElementById('salesChart'), {
        type: 'line',
        data: {
            labels: ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],
            datasets: [{
                label: 'Revenue (MMK)',
                data: <%= monthlySalesData %>,
                borderColor: '#3b82f6',
                backgroundColor: 'rgba(59,130,246,0.1)',
                fill: true,
                tension: 0.4
            }]
        }
    });

    // Stock Chart
    new Chart(document.getElementById('stockChart'), {
        type: 'doughnut',
        data: {
            labels: <%= stockLabels %>,
            datasets: [{
                data: <%= stockValues %>,
                backgroundColor: ['#ef4444', '#10b981', '#f59e0b', '#6366f1', '#ec4899']
            }]
        }
    });
</script>
</body>
</html>