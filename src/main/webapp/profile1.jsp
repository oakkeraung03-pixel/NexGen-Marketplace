<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>

<%
String email = (String) session.getAttribute("userEmail");

String name = "User";
String profileImg = "pfdefault.png";
String passwordHash = "";

if(email != null){

    try(Connection con = DBConnection.getConnection()){

        String sql =
        "SELECT username, profile_image, password_hash FROM users WHERE email=?";

        PreparedStatement pst = con.prepareStatement(sql);
        pst.setString(1,email);

        ResultSet rs = pst.executeQuery();

        if(rs.next()){

            name = rs.getString("username");

            String img = rs.getString("profile_image");

            if(img != null && !img.trim().isEmpty()){
                profileImg = img;
            }

            passwordHash = rs.getString("password_hash");

            if(passwordHash == null){
                passwordHash = "";
            }
        }

        rs.close();
        pst.close();

    }catch(Exception e){
        e.printStackTrace();
    }
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>My Profile</title>

<script src="https://cdn.tailwindcss.com"></script>

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

</head>

<body class="bg-slate-950 text-white p-8">

<div class="max-w-md mx-auto bg-slate-900 p-8 rounded-3xl border border-white/10">

    <h2 class="text-2xl font-bold mb-6 text-center">
        My Profile
    </h2>

    <div class="flex justify-center mb-6">

        <img
        src="<%= request.getContextPath() %>/Profile/<%= profileImg %>"
        onerror="this.src='<%= request.getContextPath() %>/Profile/pfdefault.png'"
        class="w-32 h-32 rounded-full object-cover border-4 border-slate-700 shadow-lg">

    </div>

    <div class="space-y-4">

        <div>
            <label class="text-xs text-slate-400 font-bold uppercase">
                Full Name
            </label>

            <div class="p-3 bg-slate-950 rounded-xl border border-white/5">
                <%= name %>
            </div>
        </div>

        <div>
            <label class="text-xs text-slate-400 font-bold uppercase">
                Email
            </label>

            <div class="p-3 bg-slate-950 rounded-xl border border-white/5">
                <%= email %>
            </div>
        </div>

        <div>

            <label class="text-xs text-slate-400 font-bold uppercase">
                Password Hash
            </label>

            <div class="relative">

                <input
                type="password"
                id="passField"
                value="<%= passwordHash %>"
                readonly
                class="w-full p-3 bg-slate-950 rounded-xl border border-white/5 outline-none">

                <button
                type="button"
                onclick="togglePass()"
                class="absolute right-3 top-3 text-slate-400">

                    <i id="eyeIcon" class="fas fa-eye"></i>

                </button>

            </div>

        </div>

    </div>

    <div class="flex gap-4 mt-8">

        <a href="seller_dashboard.jsp"
        class="flex-1 text-center py-3 bg-slate-700 rounded-xl hover:bg-slate-600 transition">
            Cancel
        </a>

        <a href="editprofile1.jsp"
        class="flex-1 text-center py-3 bg-blue-600 rounded-xl hover:bg-blue-500 transition">
            Edit Profile
        </a>

    </div>

</div>

<script>

function togglePass(){

    var field = document.getElementById("passField");
    var icon = document.getElementById("eyeIcon");

    if(field.type === "password"){
        field.type = "text";
        icon.className = "fas fa-eye-slash";
    }else{
        field.type = "password";
        icon.className = "fas fa-eye";
    }
}

</script>

</body>
</html>