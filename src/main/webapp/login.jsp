<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - NexGen</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600&display=swap" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
    <style>
        /* Starry background effect */
        body {
            background: radial-gradient(ellipse at bottom, #1B2735 0%, #090A0F 100%);
            background-attachment: fixed;
        }
        @keyframes twinkle {
            0%, 100% { opacity: 0.3; }
            50% { opacity: 1; }
        }
        .star {
            position: absolute;
            background-color: white;
            border-radius: 50%;
            animation: twinkle 3s infinite;
        }
    </style>
</head>
<body class="font-['Inter'] min-h-screen flex items-center justify-center relative overflow-hidden">

    <script>
        // Generate stars dynamically
        for(let i = 0; i < 100; i++) {
            const star = document.createElement('div');
            star.className = 'star';
            star.style.width = Math.random() * 3 + 'px';
            star.style.height = star.style.width;
            star.style.top = Math.random() * 100 + '%';
            star.style.left = Math.random() * 100 + '%';
            star.style.animationDelay = Math.random() * 3 + 's';
            document.body.appendChild(star);
        }
    </script>

    <div class="bg-[#161e2e]/80 backdrop-blur-md p-10 rounded-2xl border border-white/10 shadow-2xl w-full max-w-sm relative z-10">
        <div class="text-center mb-8">
            <h1 class="text-3xl font-extrabold text-white tracking-tight">
                <span class="text-[#f97316]">Nex</span>Gen
            </h1>
            <p class="text-slate-400 mt-2 text-sm">Welcome back! Please login to your account.</p>
        </div>

        <%-- Logic Sections Start --%>
        <% if (request.getParameter("msg") != null && request.getParameter("msg").equals("success")) { %>
            <div class="mb-6 p-3 bg-green-900/40 border border-green-500/50 text-green-400 text-xs rounded-lg text-center">
                Account created successfully! Please Login.
            </div>
        <% } %>
        
        <% if (request.getParameter("logout") != null && request.getParameter("logout").equals("success")) { %>
            <div class="mb-6 p-3 bg-emerald-900/40 border border-emerald-500/50 text-emerald-400 text-xs rounded-lg text-center">
                Logged out successfully.
            </div>
        <% } %>
        
        <%-- Error Handling Section --%>
        <% String error = request.getParameter("error"); if (error != null) { %>
            <div class="mb-6 p-3 bg-red-900/40 border border-red-500/50 text-red-400 text-xs rounded-lg text-center">
                <% if (error.equals("suspended")) { %>
                    Your account has been suspended.
                <% } else if (error.equals("wait")) { %>
                    Too many attempts! Please wait <span id="timer">30</span> seconds.
                    <script>
                        // Input box နှင့် Button များအား Disable ပြုလုပ်ခြင်း
                        document.addEventListener("DOMContentLoaded", () => {
                            const formElements = document.querySelectorAll('input, button');
                            formElements.forEach(el => el.disabled = true);
                        });

                        let timeLeft = 30;
                        const timerElement = document.getElementById('timer');
                        const countdown = setInterval(() => {
                            timeLeft--;
                            if (timerElement) timerElement.innerText = timeLeft;
                            if (timeLeft <= 0) {
                                clearInterval(countdown);
                                window.location.href = "login.jsp";
                            }
                        }, 1000);
                    </script>
                <% } else { %>
                    Invalid Email or Password.
                <% } %>
            </div>
        <% } %>
        <%-- Logic Sections End --%>

        <form action="SellerLogin" method="POST" class="space-y-5">
            <div>
                <label class="block text-xs font-medium text-slate-400 mb-1.5">Email Address</label>
                <div class="relative">
                    <span class="absolute inset-y-0 left-0 pl-3 flex items-center text-slate-500"><i class="fas fa-envelope"></i></span>
                    <input type="email" name="email" required class="w-full pl-9 pr-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-white focus:ring-2 focus:ring-[#f97316] outline-none transition-all">
                </div>
            </div>

            <div>
                <div class="flex justify-between mb-1.5">
                    <label class="block text-xs font-medium text-slate-400">Password</label>
                    <a href="#" class="text-xs text-[#f97316] hover:underline">Forgot?</a>
                </div>
                <div class="relative">
                    <span class="absolute inset-y-0 left-0 pl-3 flex items-center text-slate-500"><i class="fas fa-lock"></i></span>
                    <input type="password" name="password" required class="w-full pl-9 pr-4 py-2.5 bg-[#0f172a]/50 border border-slate-700 rounded-lg text-white focus:ring-2 focus:ring-[#f97316] outline-none transition-all">
                </div>
            </div>

            <button type="submit" class="w-full bg-[#f97316] hover:bg-[#ea580c] text-white font-bold py-3 rounded-lg transition duration-300 shadow-lg shadow-orange-900/20 mt-2">
                Login to Dashboard
            </button>
        </form>

        <p class="text-center text-xs text-slate-500 mt-6">
            Don't have an account? <a href="signup.jsp" class="text-[#f97316] font-bold hover:underline">Sign up for free</a>
        </p>
    </div>

</body>
</html>