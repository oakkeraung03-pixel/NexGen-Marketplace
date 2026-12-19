package com.nexgen.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate; // လိုအပ်သည်

import com.nexgen.util.DBConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/SubmitContractServlet")
public class SubmitContractServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp?error=Please login first");
            return;
        }

        int userId = (Integer) session.getAttribute("userId");
        String shopName = request.getParameter("shopName");
        String businessLicense = request.getParameter("license");
        String nrcNumber = request.getParameter("nrcNumber");
        String phoneNumber = request.getParameter("phoneNumber");

        // Dropdown မှ ရွေးချယ်ထားသော နှစ်အရေအတွက်ကို ရယူခြင်း
        int years = Integer.parseInt(request.getParameter("contractYears"));

        // ယနေ့ရက်စွဲမှ ရွေးချယ်ထားသောနှစ်ပေါင်းကို ပေါင်း၍ တွက်ချက်ခြင်း
        LocalDate endDate = LocalDate.now().plusYears(years);

        try (Connection con = DBConnection.getConnection()) {

            // ၁။ Pending ရှိမရှိ စစ်ဆေးခြင်း
            String checkSql = "SELECT COUNT(*) FROM contract_requests WHERE user_id = ? AND status = 'Pending'";
            try (PreparedStatement checkPst = con.prepareStatement(checkSql)) {
                checkPst.setInt(1, userId);
                try (ResultSet rs = checkPst.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        response.sendRedirect("seller_contract.jsp?error=You already have a pending application.");
                        return;
                    }
                }
            }

            // ၂။ SQL INSERT (end_date ကိုပါ ထည့်သွင်းပါ)
            // သင့် Database table ထဲတွင် end_date column ရှိမရှိ စစ်ဆေးပေးပါ။ မရှိပါက ALTER TABLE ဖြင့် ထည့်ပေးပါ။
            String sql = "INSERT INTO contract_requests (user_id, shop_name, nrc_number, phone_number, business_license, status, end_date) " +
                         "VALUES (?, ?, ?, ?, ?, 'Pending', ?)";

            try (PreparedStatement pst = con.prepareStatement(sql)) {
                pst.setInt(1, userId);
                pst.setString(2, shopName);
                pst.setString(3, nrcNumber);
                pst.setString(4, phoneNumber);
                pst.setString(5, businessLicense);
                pst.setObject(6, endDate); // LocalDate ကို DB date type သို့ ထည့်ခြင်း

                int result = pst.executeUpdate();

                if (result > 0) {
                    session.setAttribute("alertMessage", "Contract အချက်အလက်များ ပို့ပြီးပါပြီ။");
                    response.sendRedirect("wallet_singup.jsp");
                } else {
                    response.sendRedirect("seller_contract.jsp?error=Failed to submit application");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("seller_contract.jsp?error=System error occurred");
        }
    }
}