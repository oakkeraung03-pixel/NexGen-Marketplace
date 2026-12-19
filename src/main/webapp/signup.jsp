<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign Up - NexGen</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        body { background: radial-gradient(ellipse at bottom, #1B2735 0%, #090A0F 100%); background-attachment: fixed; }
        @keyframes twinkle { 0%, 100% { opacity: 0.3; } 50% { opacity: 1; } }
        .star { position: absolute; background-color: white; border-radius: 50%; animation: twinkle 3s infinite; }
    </style>
</head>
<body class="font-['Inter'] min-h-screen flex items-center justify-center p-4 relative overflow-hidden">

    <script>
        for(let i = 0; i < 80; i++) {
            const star = document.createElement('div');
            star.className = 'star';
            star.style.width = Math.random() * 2 + 'px';
            star.style.height = star.style.width;
            star.style.top = Math.random() * 100 + '%';
            star.style.left = Math.random() * 100 + '%';
            star.style.animationDelay = Math.random() * 3 + 's';
            document.body.appendChild(star);
        }
    </script>

    <div class="bg-[#161e2e]/80 backdrop-blur-md p-8 rounded-2xl border border-white/10 shadow-2xl w-full max-w-md relative z-10">
        <div class="text-center mb-6">
            <h1 class="text-3xl font-extrabold text-white">
                <span class="text-[#f97316]">Nex</span>Gen
            </h1>
            <p class="text-slate-400 text-sm mt-2">Create your account to get started</p>
        </div>

        <form action="SellerSignup" method="POST" onsubmit="return validatePassword()" enctype="multipart/form-data" class="space-y-4">
            
            <div class="flex justify-center mb-6">
                <div class="relative w-24 h-24">
                    <div id="profilePreview" class="w-24 h-24 rounded-full border-2 border-[#f97316] bg-[#0f172a] flex items-center justify-center overflow-hidden">
                        <i id="defaultIcon" class="fa-solid fa-user text-4xl text-slate-600"></i>
                        <img id="uploadedImg" src="#" alt="Profile" class="hidden w-full h-full object-cover">
                    </div>
                    
                    <label for="fileInput" class="absolute bottom-0 right-0 bg-[#f97316] text-white rounded-full w-8 h-8 flex items-center justify-center cursor-pointer hover:bg-[#ea580c] transition shadow-lg">
                        <i class="fa-solid fa-plus"></i>
                    </label>
                    <input type="file" name="profile_image" id="fileInput" accept="image/*" class="hidden" onchange="previewImage(event)">
                </div>
            </div>

            <div>
                <label class="block text-xs font-semibold text-slate-400">Full Name</label> 
                <input type="text" name="username" required class="w-full mt-1 px-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-white focus:ring-2 focus:ring-[#f97316] outline-none">
            </div>

            <div>
                <label class="block text-xs font-semibold text-slate-400">Email Address</label> 
                <input type="email" name="email" required oninput="this.value = this.value.toLowerCase()" class="w-full mt-1 px-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-white focus:ring-2 focus:ring-[#f97316] outline-none">
            </div>

            <div class="grid grid-cols-2 gap-4">
                <div>
                    <label class="block text-xs font-semibold text-slate-400">Password</label>
                    <div class="relative">
                        <input type="password" name="password" id="password" required class="w-full mt-1 px-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-white focus:ring-2 focus:ring-[#f97316] outline-none">
                        <i class="fa-solid fa-eye absolute right-3 top-4 cursor-pointer text-slate-500" onclick="togglePassword('password')"></i>
                    </div>
                </div>
                <div>
                    <label class="block text-xs font-semibold text-slate-400">Confirm</label>
                    <div class="relative">
                        <input type="password" id="confirm_password" required class="w-full mt-1 px-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-white focus:ring-2 focus:ring-[#f97316] outline-none">
                        <i class="fa-solid fa-eye absolute right-3 top-4 cursor-pointer text-slate-500" onclick="togglePassword('confirm_password')"></i>
                    </div>
                </div>
            </div>
            <p id="passwordError" class="text-red-500 text-[10px] hidden"></p>

            <div>
                <label class="block text-xs font-semibold text-slate-400">Join as</label> 
                <select name="role" class="w-full mt-1 px-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-slate-300 focus:ring-2 focus:ring-[#f97316] outline-none">
                    <option>Customer</option><option>Seller</option>
                </select>
            </div>

            <button type="submit" class="w-full bg-[#f97316] hover:bg-[#ea580c] text-white font-bold py-3 rounded-lg transition shadow-lg shadow-orange-900/20">
                Create Account
            </button>
        </form>

        <p class="text-center text-xs text-slate-500 mt-6">
            Already have an account? <a href="login.jsp" class="text-[#f97316] font-bold hover:underline">Login here</a>
        </p>
    </div>

    <script>
        function previewImage(event) {
            const reader = new FileReader();
            reader.onload = function() {
                const img = document.getElementById('uploadedImg');
                img.src = reader.result;
                img.classList.remove('hidden');
                document.getElementById('defaultIcon').classList.add('hidden');
            }
            reader.readAsDataURL(event.target.files[0]);
        }

        function togglePassword(id) {
            const field = document.getElementById(id);
            field.type = (field.type === "password") ? "text" : "password";
        }

        function validatePassword() {
            var password = document.getElementById("password").value;
            var confirm_password = document.getElementById("confirm_password").value;
            var errorText = document.getElementById("passwordError");
            var fileInput = document.getElementById("fileInput");
            
            // ၁။ ပုံရွေးချယ်ထားခြင်းရှိမရှိ စစ်ဆေးခြင်း
            if (fileInput.files.length === 0) {
                alert("Please upload your profile image.");
                return false;
            }

            // ၂။ Password စစ်ဆေးခြင်း
            var strongRegex = /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$/;

            if (!strongRegex.test(password)) {
                errorText.innerText = "Password must be at least 8 chars, with uppercase, lowercase, number, and special character.";
                errorText.classList.remove("hidden");
                return false;
            } else if (password !== confirm_password) {
                errorText.innerText = "Passwords do not match!";
                errorText.classList.remove("hidden");
                return false;
            } else {
                errorText.classList.add("hidden");
                return true;
            }
        }
    </script>
</body>
</html>