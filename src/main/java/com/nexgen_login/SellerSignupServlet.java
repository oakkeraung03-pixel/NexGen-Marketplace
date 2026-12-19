package com.nexgen_login;

import java.io.File;
import java.io.IOException;

import com.dao.Seller;
import com.dao.SellerDao;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@WebServlet("/SellerSignup")
@MultipartConfig
public class SellerSignupServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        // Profile Image ဖမ်းယူခြင်း
        Part filePart = request.getPart("profile_image");
        String fileName = filePart.getSubmittedFileName();

        // အရေးကြီး: ပုံသိမ်းမည့် Path သတ်မှတ်ခြင်း
        String uploadPath = getServletContext().getRealPath("") + "Profile";

        // Folder မရှိရင် အလိုလိုဆောက်ပေးမယ်
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        // ဖိုင်ကို ရေးခြင်း
        String filePath = uploadPath + File.separator + fileName;
        filePart.write(filePath);

        // Model ထဲသို့ filename ကို ထည့်ခြင်း
        Seller seller = new Seller(username, email, password, role, fileName);
        SellerDao dao = new SellerDao();

        if(dao.isEmailExists(email)) {
            request.setAttribute("enteredname", username);
            request.setAttribute("duplicateemail", "This email address is already registered!");
            request.getRequestDispatcher("signup.jsp").forward(request, response);
            return;
        }

        if(dao.registerseller(seller)) {
            response.sendRedirect("login.jsp");
        } else {
            response.sendRedirect("signup.jsp?msg=error");
        }
    }
}