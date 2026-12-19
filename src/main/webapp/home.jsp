<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page
	import="java.util.List, java.util.ArrayList, com.nexgen.model.User, com.nexgen.model.Product, com.dao.ProductDAO, com.nexgen.model.CartItem, com.nexgen.model.Category, java.sql.*, com.nexgen.util.DBConnection"%>
<%
String userEmail = (String) session.getAttribute("userEmail");
Integer userId = (Integer) session.getAttribute("userId");
String userRole = (String) session.getAttribute("userRole");
boolean isSeller = (userRole != null && userRole.equals("Seller"));

User user = null;
boolean hasWallet = false;

if (userEmail != null) {
	user = new User();
	user.setEmail(userEmail);
	user.setRole(userRole);
	user.setUsername(userEmail.split("@")[0]);

	// Wallet ရှိမရှိ စစ်ဆေးခြင်း
	if (!isSeller && userId != null) {
		try (Connection con = DBConnection.getConnection()) {
	String walletSql = "SELECT wallet_id FROM Wallets WHERE user_id = ?";
	try (PreparedStatement pstmt = con.prepareStatement(walletSql)) {
		pstmt.setInt(1, userId);
		try (ResultSet rs = pstmt.executeQuery()) {
			if (rs.next())
				hasWallet = true;
		}
	}
		} catch (Exception e) {
	e.printStackTrace();
		}
	}
}

ProductDAO dao = new ProductDAO();
List<Product> products = dao.getAllProducts();
List<Category> categories = dao.getAllCategories();
List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
int cartCount = (cart != null) ? cart.size() : 0;
%>

<%
if (isSeller) {
%>
<a href="seller_dashboard.jsp"
	style="position: fixed; top: 80px; right: 20px; background: #f97316; color: white; padding: 12px 24px; border-radius: 50px; font-weight: 700; box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.3); z-index: 9999; text-decoration: none; display: flex; align-items: center; gap: 8px;">
	<i class="fas fa-gauge"></i> Back to Seller Dashboard
</a>
<%
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>NexGen | Premium Shop</title>
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link
	href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;600;800&display=swap"
	rel="stylesheet">
<style>
:root {
	--bg: #f8fafc;
	--nav: #ffffff;
	--text: #1e293b;
	--gold: #f59e0b;
	--card: #ffffff;
}

.dark {
	--bg: #020617;
	--nav: #0f172a;
	--text: #f8fafc;
	--gold: #fbbf24;
	--card: #1e293b;
}

body {
	margin: 0;
	font-family: 'Poppins', sans-serif;
	background: var(--bg);
	color: var(--text);
	transition: 0.3s;
}

.navbar {
	background: var(--nav);
	padding: 15px 5%;
	display: flex;
	align-items: center;
	justify-content: space-between;
	position: sticky;
	top: 0;
	z-index: 1000;
	box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.nav-link {
	text-decoration: none;
	color: var(--text);
	font-weight: 500;
	font-size: 14px;
	display: flex;
	align-items: center;
	gap: 8px;
	transition: 0.3s;
	cursor: pointer;
}

.nav-link:hover {
	color: var(--gold);
}

.search-bar {
	background: var(--bg);
	padding: 10px 20px;
	border-radius: 25px;
	display: flex;
	align-items: center;
	width: 40%;
	border: 1px solid var(--gold);
}

.search-bar input {
	border: none;
	background: none;
	outline: none;
	width: 100%;
	margin-left: 10px;
	color: var(--text);
}

.card {
	background: var(--card);
	border-radius: 20px;
	padding: 20px;
	transition: 0.4s;
	border: 1px solid rgba(148, 163, 184, 0.1);
	display: flex;
	flex-direction: column;
}

.card:hover {
	transform: translateY(-10px);
	box-shadow: 0 20px 25px rgba(0, 0, 0, 0.2);
}

.btn-add {
	width: 100%;
	padding: 12px;
	border-radius: 12px;
	border: none;
	background: var(--text);
	color: var(--nav);
	font-weight: 600;
	cursor: pointer;
	transition: 0.3s;
	margin-top: auto;
}

.btn-add:hover {
	background: var(--gold);
}

.theme-toggle {
	cursor: pointer;
	padding: 8px 12px;
	border-radius: 50%;
	border: none;
	background: var(--gold);
	color: white;
}

.stock-tag {
	font-size: 12px;
	font-weight: 600;
	margin-bottom: 8px;
}

.desc-text {
	font-size: 13px;
	color: #64748b;
	margin-bottom: 10px;
	min-height: 40px;
}
</style>
</head>
<body>

	<nav class="navbar">
		<div style="font-weight: 800; font-size: 24px;">
			NEX<span style="color: var(--gold)">GEN</span>
		</div>
		<div
			style="position: relative; width: 120px; border: 1px solid var(--gold); border-radius: 25px; padding: 10px; display: flex; align-items: center; gap: 8px;">
			<i class="fas fa-bars"></i> <span id="selectedCategoryName">All</span>
			<select id="categoryFilter" onchange="filterProducts()"
				style="position: absolute; width: 100%; height: 100%; opacity: 0; cursor: pointer; left: 0;">
				<option value="0">All</option>
				<%
				for (Category c : categories) {
				%>
				<option value="<%=c.getId()%>"><%=c.getName()%></option>
				<%
				}
				%>
			</select>
		</div>
		<div
			style="position: relative; width: 160px; border: 1px solid var(--gold); border-radius: 25px; padding: 10px; display: flex; align-items: center; gap: 8px;">
			<i class="fas fa-store"></i> <span id="selectedShopName">All
				Shops</span> <select id="shopFilter"
				onchange="updateShopName(this); filterProducts()"
				style="position: absolute; width: 100%; height: 100%; opacity: 0; cursor: pointer; left: 0;">
				<option value="all">All Shops</option>
				<%
				java.util.Set<String> shopNames = new java.util.HashSet<>();
				for (Product p : products) {
					if (p.getShopName() != null)
						shopNames.add(p.getShopName());
				}
				for (String s : shopNames) {
				%>
				<option value="<%=s.toLowerCase()%>"><%=s%></option>
				<%
				}
				%>
			</select>
		</div>

		<div class="search-bar" style="width: 40%;">
			<i class="fas fa-search" style="color: var(--gold);"></i> <input
				type="text" id="searchInput" onkeyup="filterProducts()"
				placeholder="Search products...">
		</div>

		<div style="display: flex; gap: 20px; align-items: center;">
			<button class="theme-toggle"
				onclick="document.body.classList.toggle('dark')">
				<i class="fas fa-adjust"></i>
			</button>
			<a href="cart.jsp" class="nav-link"><i
				class="fas fa-shopping-cart"></i> Cart (<%=cartCount%>)</a>
			<%
			if (user != null) {
			%>
			<a href="profile.jsp" class="nav-link"><i class="fas fa-user"></i>
				Profile</a> <a onclick="checkWalletAndRedirect('<%=hasWallet%>')"
				class="nav-link"><i class="fas fa-wallet"></i> Wallet</a> <a
				href="orders.jsp" class="nav-link"><i class="fas fa-box"></i>
				Orders</a> <a href="logout" style="color: #ef4444;" class="nav-link"><i
				class="fas fa-sign-out-alt"></i> Logout</a>
			<%
			} else {
			%>
			<a href="login.jsp" class="nav-link"><i
				class="fas fa-sign-in-alt"></i> Login</a>
			<%
			}
			%>
		</div>
	</nav>

	<div style="padding: 40px 5%;">
		<h2 style="margin-bottom: 30px;"><%=(user != null) ? "Welcome back, " + user.getUsername() : "Latest Arrivals"%></h2>
		<div id="productGrid"
			style="display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 30px;">
			<%
			for (Product p : products) {
			%>
			<div class="card product-item"
				data-name="<%=p.getName().toLowerCase()%>"
				data-category="<%=p.getCategoryId()%>"
				data-seller="<%=(p.getShopName() != null) ? p.getShopName().toLowerCase() : ""%>">
				<img src="displayImage?name=<%=p.getImageUrl()%>"
					style="width: 100%; height: 200px; object-fit: cover; border-radius: 15px; margin-bottom: 15px;">
				<h3 style="margin: 0 0 5px;"><%=p.getName()%></h3>
				<div style="font-size: 12px; color: #64748b; margin: 5px 0;">
					<i class="fas fa-store" style="color: var(--gold);"></i> Sold by:
					<%=(p.getShopName() != null) ? p.getShopName() : "NexGen Official"%>
				</div>
				<div class="stock-tag">
					<%
					if (p.getStockQuantity() > 0) {
					%>
					<span style="color: #10b981;"><i class="fas fa-box"></i>
						Stock: <%=p.getStockQuantity()%></span>
					<%
					} else {
					%>
					<span style="color: #ef4444;"><i class="fas fa-times-circle"></i>
						Out of Stock</span>
					<%
					}
					%>
				</div>
				<p class="desc-text"><%=(p.getDescription() != null && p.getDescription().length() > 60)
		? p.getDescription().substring(0, 60) + "..."
		: (p.getDescription() != null ? p.getDescription() : "No description")%></p>
				<p
					style="color: var(--gold); font-weight: 700; font-size: 18px; margin-bottom: 15px;"><%=String.format("%,.0f", p.getPrice())%>
					MMK
				</p>

				<%
				if (isSeller) {
				%>
				<button class="btn-add"
					style="background: #64748b; cursor: not-allowed;" disabled>Add to Cart</button>
				<%
				} else {
				%>
				<form
					action="<%=(p.getStockQuantity() > 0) ? ((user != null) ? "addToCart" : "login.jsp") : "#"%>"
					method="GET">
					<input type="hidden" name="id" value="<%=p.getId()%>">
					<button type="submit" class="btn-add"
						<%=p.getStockQuantity() <= 0 ? "disabled style='background:#94a3b8; cursor:not-allowed;'" : ""%>>
						<%=p.getStockQuantity() > 0 ? "Add to Cart" : "Out of Stock"%>
					</button>
				</form>
				<%
				}
				%>
			</div>
			<%
			}
			%>
		</div>
	</div>

	<script>
		function updateShopName(el) {
			document.getElementById('selectedShopName').innerText = el.options[el.selectedIndex].text;
		}

		// Wallet စစ်ဆေးသည့် Function
		function checkWalletAndRedirect(hasWallet) {
			if (hasWallet === "true") {
				window.location.href = "wallet_management.jsp";
			} else {
				window.location.href = "wallet_singup.jsp";
			}
		}

		function filterProducts() {
			let input = document.getElementById('searchInput').value
					.toLowerCase();
			let selectedCat = document.getElementById('categoryFilter').value
					.toString();
			let selectedShop = document.getElementById('shopFilter').value
					.toLowerCase();
			let items = document.getElementsByClassName('product-item');
			for (let i = 0; i < items.length; i++) {
				let name = items[i].getAttribute('data-name');
				let cat = items[i].getAttribute('data-category').toString();
				let seller = items[i].getAttribute('data-seller');
				items[i].style.display = (name.includes(input)
						&& (selectedCat === "0" || cat === selectedCat) && (selectedShop === "all" || seller
						.includes(selectedShop))) ? "flex" : "none";
			}
		}
	</script>
</body>
</html>