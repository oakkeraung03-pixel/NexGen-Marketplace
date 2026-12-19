<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection" %>
<%
    String email = (String) session.getAttribute("userEmail");
    if (email == null) { response.sendRedirect("login.jsp"); return; }
    
    String username = "", profileImg = "pfdefault.png";
    try (Connection con = DBConnection.getConnection()) {
        String sql = "SELECT username, profile_image FROM users WHERE email = ?";
        PreparedStatement pst = con.prepareStatement(sql);
        pst.setString(1, email);
        ResultSet rs = pst.executeQuery();
        if (rs.next()) {
            username = rs.getString("username");
            if(rs.getString("profile_image") != null) profileImg = rs.getString("profile_image");
        }
    } catch(Exception e) { e.printStackTrace(); }
%>

<!DOCTYPE html>
<html>
<head>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body class="bg-slate-950 text-white p-8">
    <div class="max-w-md mx-auto bg-slate-900 p-8 rounded-3xl border border-white/10">
        <h2 class="text-2xl font-bold mb-6 text-center">Edit Profile</h2>
        
        <form action="UpdateProfileServlet" method="POST" enctype="multipart/form-data" class="space-y-5">
            <div class="flex justify-center">
                <div class="relative w-32 h-32">
                    <img id="previewImage" src="Profile/<%= profileImg %>" onerror="this.src='pfdefault.png'" class="w-32 h-32 rounded-full object-cover border-4 border-slate-700">
                    <input type="file" name="profile_image" id="imgInput" class="hidden">
                    <label for="imgInput" class="absolute bottom-0 right-0 bg-blue-600 p-2 rounded-full cursor-pointer"><i class="fas fa-camera"></i></label>
                </div>
            </div>

            <div><label class="text-xs text-slate-400">EMAIL (Cannot be changed)</label>
                <input type="text" value="<%= email %>" readonly class="w-full mt-2 p-3 bg-slate-950 rounded-xl border border-white/10 text-slate-500">
            </div>

            <div><label class="text-xs text-slate-400">USERNAME</label>
                <input type="text" name="username" value="<%= username %>" class="w-full mt-2 p-3 bg-slate-950 rounded-xl border border-white/10 outline-none focus:border-blue-500">
            </div>

           <div><label class="text-xs text-slate-400">NEW PASSWORD</label>
                <input type="password" name="new_password" placeholder="Enter new password" class="w-full mt-2 p-3 bg-slate-950 rounded-xl border border-white/10 outline-none focus:border-blue-500">
            </div>
			<div class="flex gap-4 pt-4">
                <a href="profile.jsp" class="flex-1 text-center py-3 bg-slate-700 rounded-xl hover:bg-slate-600 transition font-bold">
                    Cancel
                </a>
                <button type="submit" class="flex-[2] py-3 bg-blue-600 rounded-xl font-bold hover:bg-blue-500 transition">
                    Save Changes
                </button>
            </div>
        </form>
    </div>
    <script>
    // ပုံရွေးလိုက်တာနဲ့ ချက်ချင်း Preview ပြပေးမယ့် Function
    const imgInput = document.getElementById('imgInput');
    const profileImg = document.querySelector('img[src*="Profile/"]'); // သို့မဟုတ် ပုံရဲ့ id ကိုသုံးပါ

    imgInput.addEventListener('change', function() {
        const file = this.files[0];
        if (file) {
            const reader = new FileReader();
            reader.onload = function(e) {
                profileImg.src = e.target.result; // ပုံအသစ်ကို ချက်ချင်းတင်ပေးမယ်
            }
            reader.readAsDataURL(file);
        }
    });

    function togglePass() {
        var x = document.getElementById("passField");
        var icon = document.getElementById("eyeIcon");
        if (x.type === "password") { x.type = "text"; icon.className = "fas fa-eye-slash"; } 
        else { x.type = "password"; icon.className = "fas fa-eye"; }
    }
</script>
</body>
</html>