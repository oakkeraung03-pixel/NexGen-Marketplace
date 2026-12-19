package com.nexgen.servlet;

import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/displayImage")
public class ImageDisplayServlet extends HttpServlet {
    private static final String IMAGE_DIR = "/Users/myohlaingoo/Documents/nexgen_product_img/";

    @Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String imageName = request.getParameter("name");

        // 1. Image name မရှိရင် default ကိုသုံးမယ်
        if (imageName == null || imageName.isEmpty()) {
            imageName = "default_product.jpg";
        }

        File file = new File(IMAGE_DIR, imageName);

        // 2. တကယ်လို့ request လုပ်တဲ့ပုံ မရှိရင် default_product.jpg ကိုပြမယ်
        if (!file.exists()) {
            System.out.println("File not found: " + file.getAbsolutePath());
            file = new File(IMAGE_DIR, "default_product.jpg");
        }

        // 3. နောက်ဆုံးအနေနဲ့ default_product.jpg ပါ မရှိတော့ရင် error တက်မှာစိုးလို့ စစ်မယ်
        if (!file.exists()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String contentType = getServletContext().getMimeType(file.getName());
        response.setContentType(contentType != null ? contentType : "image/jpeg");
        response.setContentLength((int) file.length());

        try (FileInputStream in = new FileInputStream(file);
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[4096];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
    }
}