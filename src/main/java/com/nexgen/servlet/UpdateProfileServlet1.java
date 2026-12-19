package com.nexgen.servlet;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

@WebServlet("/UpdateProfileServlet1")
@MultipartConfig
public class UpdateProfileServlet1 extends HttpServlet {
    @Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = (String) request.getSession().getAttribute("userEmail");
        String username = request.getParameter("username");
        String newPassword = request.getParameter("new_password");
        Part filePart = request.getPart("profile_image");
        String fileName = null;

        // ၁။ ပုံသိမ်းခြင်း
        if (filePart != null && filePart.getSize() > 0) {
            String uploadPath = getServletContext().getRealPath("") + "Profile" + File.separator;
            File dir = new File(uploadPath);
            if (!dir.exists()) dir.mkdirs();
            fileName = email.replaceAll("[^a-zA-Z0-9]", "_") + ".jpg";
            filePart.write(uploadPath + fileName);
        }

        // ၂။ Database Update
        try (Connection con = DBConnection.getConnection()) {
            String sql;
            PreparedStatement pst;

            if (fileName != null && newPassword != null && !newPassword.isEmpty()) {
                sql = "UPDATE users SET username=?, profile_image=?, password_hash=? WHERE email=?";
                pst = con.prepareStatement(sql);
                pst.setString(1, username); pst.setString(2, fileName); pst.setString(3, newPassword); pst.setString(4, email);
            } else if (fileName != null) {
                sql = "UPDATE users SET username=?, profile_image=? WHERE email=?";
                pst = con.prepareStatement(sql);
                pst.setString(1, username); pst.setString(2, fileName); pst.setString(3, email);
            } else {
                sql = "UPDATE users SET username=? WHERE email=?";
                pst = con.prepareStatement(sql);
                pst.setString(1, username); pst.setString(2, email);
            }
            pst.executeUpdate();
            response.sendRedirect("profile1.jsp?success=1");
        } catch (Exception e) { e.printStackTrace(); }
    }
}