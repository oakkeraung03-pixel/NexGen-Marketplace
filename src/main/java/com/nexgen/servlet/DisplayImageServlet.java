package com.nexgen.servlet;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;


public class DisplayImageServlet extends HttpServlet {

    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String email = request.getParameter("email");
        String imgPath = null;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT profile_image FROM users WHERE email = ?")) {
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                imgPath = rs.getString("profile_image");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        // DEBUG: console မှာ path ထွက်မထွက် အရင်ကြည့်ပါ
        System.out.println("Path Found: " + imgPath);


        if (imgPath != null && !imgPath.trim().isEmpty()) {
            File imageFile = new File(imgPath);


            if (imageFile.exists()) {
                // Content Type ကို သေချာသတ်မှတ်ပါ
                String mimeType = getServletContext().getMimeType(imageFile.getName());
                response.setContentType(mimeType != null ? mimeType : "image/jpeg");

                try (FileInputStream in = new FileInputStream(imageFile);
                     OutputStream out = response.getOutputStream()) {
                    byte[] buffer = new byte[4096];
                    int bytesRead;
                    while ((bytesRead = in.read(buffer)) != -1) {
                        out.write(buffer, 0, bytesRead);
                    }
                }
            } else {
                System.out.println("File does not exist on Disk: " + imgPath);
                System.out.println("Path Found = " + imgPath);



                System.out.println("Exists = " + imageFile.exists());
                System.out.println("Length = " + imageFile.length());
            }
        }
    }
}