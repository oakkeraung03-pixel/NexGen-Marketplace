package com.nexgen.servlet;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import com.dao.ProductDAO;
import com.nexgen.model.Product;
import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

@WebServlet("/AddProduct")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,       // 10MB
    maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class AddProductServlet extends HttpServlet {
	private static final String UPLOAD_DIR = "/Users/myohlaingoo/Documents/nexgen_product_img/";


    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        try {
            // ၁။ Form Data များကို ရယူခြင်း
            String name = request.getParameter("productName");
            String priceStr = request.getParameter("productPrice");
            String stockStr = request.getParameter("productStock");
            String catIdStr = request.getParameter("productCategory");
            String description = request.getParameter("productDesc");

            // Data Validation: Null ဖြစ်နေရင် Error မတက်အောင် စစ်ဆေးခြင်း
            if (name == null || priceStr == null || stockStr == null || catIdStr == null) {
                response.sendRedirect("seller_dashboard.jsp?error=MissingData");
                return;
            }

            double price = Double.parseDouble(priceStr);
            int stock = Integer.parseInt(stockStr);
            int catId = Integer.parseInt(catIdStr);

            // ၂။ Session စစ်ဆေးခြင်း
            HttpSession session = request.getSession();
            String userEmail = (String) session.getAttribute("userEmail");
            if (userEmail == null) {
                response.sendRedirect("login.jsp?error=SessionExpired");
                return;
            }

            // ၃။ Image Upload လုပ်ခြင်း
         // ၃။ Image Upload လုပ်ခြင်း
         // အောက်ပါအတိုင်း ပြင်ရေးပါ (Hardcoded path ကိုသုံးပါ)
         String uploadPath = "/Users/myohlaingoo/Documents/nexgen_product_img/";
         File uploadDir = new File(uploadPath);
         if (!uploadDir.exists()) uploadDir.mkdirs(); // Folder မရှိရင် အလိုလိုဆောက်ပေးမယ်

         Part filePart = request.getPart("productImage");
         String savedFileName = "default_product.jpg";

         if (filePart != null && filePart.getSize() > 0) {
             String originalFileName = filePart.getSubmittedFileName();
             savedFileName = System.currentTimeMillis() + "_" + originalFileName;

             // ဒီနေရာမှာ uploadPath ကို အတိအကျ သုံးပါ
             filePart.write(uploadPath + File.separator + savedFileName);
             System.out.println("File saved to: " + uploadPath + savedFileName); // Console မှာ စစ်ဆေးရန်
         }

            // ၄။ Seller ID ရှာဖွေခြင်း
            int sellerId = 0;
            try (Connection con = DBConnection.getConnection()) {
                String userSql = "SELECT user_id FROM Users WHERE email = ?";
                try (PreparedStatement ps = con.prepareStatement(userSql)) {
                    ps.setString(1, userEmail);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) sellerId = rs.getInt("user_id");
                    }
                }
            }

            if (sellerId == 0) {
                response.sendRedirect("seller_dashboard.jsp?error=InvalidSeller");
                return;
            }

            // ၅။ Product Object တည်ဆောက်ပြီး DAO မှတဆင့် သိမ်းဆည်းခြင်း
            Product product = new Product();
            product.setName(name);
            product.setPrice(price);
            product.setCategoryId(catId);
            product.setSellerId(sellerId);
            product.setImageUrl(savedFileName);
            product.setDescription(description);
            product.setStockQuantity(stock);

            ProductDAO dao = new ProductDAO();
            if (dao.addProduct(product)) {
                response.sendRedirect("home.jsp?success=ProductPosted");
            } else {
                response.sendRedirect("seller_dashboard.jsp?error=DatabaseError");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("seller_dashboard.jsp?error=InvalidNumberFormat");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("seller_dashboard.jsp?error=" + e.getMessage());
        }
    }
}