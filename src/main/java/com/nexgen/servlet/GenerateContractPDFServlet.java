//package com.nexgen.servlet;
//
//import com.itextpdf.text.*;
//import com.itextpdf.text.pdf.PdfWriter;
//import jakarta.servlet.annotation.WebServlet;
//import jakarta.servlet.http.*;
//import java.io.IOException;
//
//@WebServlet("/GenerateContractPDF")
//public class GenerateContractPDF extends HttpServlet {
//    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
//        response.setContentType("application/pdf");
//        response.setHeader("Content-Disposition", "attachment; filename=NexGen_Contract.pdf");
//
//        try {
//            Document document = new Document();
//            PdfWriter.getInstance(document, response.getOutputStream());
//            document.open();
//
//            document.add(new Paragraph("PARTNERSHIP AGREEMENT", FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18)));
//            document.add(new Paragraph(" "));
//            document.add(new Paragraph("This is the official digital contract between NexGen Marketplace and the Seller."));
//            document.add(new Paragraph(" "));
//            document.add(new Paragraph("1. Commission: 5% per transaction."));
//            document.add(new Paragraph("2. Quality Standards: Merchant must maintain product quality."));
//
//            document.close();
//        } catch (Exception e) { e.printStackTrace(); }
//    }
//}