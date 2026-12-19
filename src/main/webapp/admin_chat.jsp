<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.nexgen.util.DBConnection"%>

<%
    String sessionUserEmail = (String) session.getAttribute("userEmail");

    if(sessionUserEmail == null){
        response.sendRedirect("login.jsp?error=Please login first.");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Admin Support Center</title>

<script src="https://cdn.tailwindcss.com"></script>

<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght=400;500;600;700&display=swap" rel="stylesheet">

<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>

    body{
        font-family:'Plus Jakarta Sans',sans-serif;
        background:#0b0d19;
    }

    .chat-scroll{
        height:calc(100vh - 240px);
    }

    ::-webkit-scrollbar{
        width:6px;
    }

    ::-webkit-scrollbar-track{
        background:#080a12;
    }

    ::-webkit-scrollbar-thumb{
        background:#1e264e;
        border-radius:10px;
    }

    ::-webkit-scrollbar-thumb:hover{
        background:#2563eb;
    }

</style>

</head>

<body class="text-slate-200 overflow-hidden">

<div class="flex h-screen w-screen">

<!--     <aside class="w-72 bg-[#090b14] border-r border-[#161b33] flex flex-col">

        <div>

            <div class="p-6 flex items-center space-x-3">

                <div class="w-8 h-8 bg-blue-600 rounded-lg flex items-center justify-center shadow-lg shadow-blue-500/30">
                    <i class="fas fa-shield-alt text-white text-sm"></i>
                </div>

                <span class="text-xl font-bold tracking-wider text-white">
                    NexGen HQ
                </span>

            </div>

            <nav class="px-4 py-2 space-y-1">

                <a href="admin.jsp"
                   class="flex items-center px-4 py-3 mb-3 text-xs font-semibold rounded-xl bg-slate-800/50 hover:bg-slate-800 text-slate-300 border border-[#232c5a] transition group">
                    <i class="fas fa-arrow-left mr-2.5 text-slate-500 group-hover:text-blue-400 transition-colors"></i>
                    Back to Admin Dashboard
                </a>

                <a href="admin_dashboard.jsp"
                   class="flex items-center px-4 py-3 text-sm font-medium rounded-xl text-slate-400 hover:bg-[#12162b] transition">

                    <i class="fas fa-chart-pie mr-3"></i>
                    Dashboard

                </a>

                <a href="user_management.jsp"
                   class="flex items-center px-4 py-3 text-sm font-medium rounded-xl text-slate-400 hover:bg-[#12162b] transition">

                    <i class="fas fa-users mr-3"></i>
                    Users

                </a>

                <a href="#"
                   class="flex items-center px-4 py-3 text-sm font-medium rounded-xl bg-gradient-to-r from-blue-600/20 to-transparent text-blue-400 border-l-4 border-blue-500 font-semibold">

                    <i class="fas fa-headset mr-3"></i>
                    Support Center

                </a>

            </nav>

        </div>

 -->

    <div class="flex-1 flex flex-col bg-[#0b0d19]">

        <header class="h-20 border-b border-[#161b33] px-8 flex items-center justify-between">

            <div>

                <h1 class="text-lg font-bold text-white tracking-wide">
                    Merchant Communication Terminal
                </h1>

                <p class="text-xs text-slate-500">
                    Real-time support operations network.
                </p>

            </div>

        </header>

        <main class="flex-1 flex overflow-hidden">

            <div class="w-80 border-r border-[#161b33] bg-[#080a12] flex flex-col">

                <div class="p-4 border-b border-[#161b33]">

                    <input
                        type="text"
                        id="merchantFilter"
                        placeholder="Filter merchants..."
                        class="w-full bg-[#11152c] border border-[#222a55] rounded-xl px-4 py-2 text-xs text-slate-300 outline-none focus:border-blue-500 transition">

                </div>

                <div class="flex-1 overflow-y-auto p-2 space-y-1" id="merchantListContainer">

                    <%
                        String sellerSql = "SELECT email, username FROM Users WHERE role='Seller'";

                        try(
                            Connection con = DBConnection.getConnection();
                            Statement stmt = con.createStatement();
                            ResultSet rs = stmt.executeQuery(sellerSql)
                        ){

                            boolean hasSellers = false;

                            while(rs.next()){

                                hasSellers = true;

                                String sEmail = rs.getString("email");
                                String sellerName = rs.getString("username");

                                String shortCode =
                                    sellerName.length() >= 2
                                    ? sellerName.substring(0,2).toUpperCase()
                                    : "S";
                    %>

                    <div onclick="selectSeller('<%= sEmail %>', this)"
                         class="merchant-node p-3 flex items-center cursor-pointer rounded-xl hover:bg-[#11152c] border border-transparent hover:border-[#1e254c] transition group">

                        <div class="w-9 h-9 rounded-lg bg-blue-600/10 text-blue-400 group-hover:bg-blue-600 group-hover:text-white flex items-center justify-center font-bold mr-3 transition-all duration-300">

                            <%= shortCode %>

                        </div>

                        <div class="flex-1 min-w-0">

                            <div class="flex justify-between items-center">

                                <h4 class="text-xs font-bold text-slate-200 truncate">
                                    <%= sellerName %>
                                </h4>

                                <span class="w-1.5 h-1.5 bg-green-500 rounded-full"></span>

                            </div>

                            <p class="text-[10px] text-slate-500 font-mono truncate mt-0.5">
                                <%= sEmail %>
                            </p>

                        </div>

                    </div>

                    <%
                            }

                            if(!hasSellers){
                    %>

                    <div class="text-center text-slate-600 text-xs py-10 font-mono">
                        No active merchants found.
                    </div>

                    <%
                            }

                        }catch(Exception e){
                    %>

                    <div class="text-center text-rose-500 text-xs p-4 font-mono">
                        SQL Error: <%= e.getMessage() %>
                    </div>

                    <%
                        }
                    %>

                </div>

            </div>

            <div class="flex-1 flex flex-col bg-[#090b15]">

                <div id="chatWithHeader"
                     class="h-12 border-b border-[#161b33] px-6 flex items-center text-[11px] font-mono text-slate-500 uppercase tracking-widest bg-[#070910]">

                    SECURE STREAM SYNC : OFFLINE

                </div>

                <div id="chatContainer"
                     class="flex-1 p-6 overflow-y-auto space-y-4 chat-scroll flex flex-col bg-[#080a13]/30">

                    <div class="text-center text-slate-600 text-xs my-auto font-mono">

                        <i class="fas fa-terminal mb-2 text-lg block text-blue-500/40"></i>

                        Awaiting secure uplink bridge routing selection...

                    </div>

                </div>

                <div class="p-4 border-t border-[#161b33] bg-[#070910]">

                    <form onsubmit="sendMessage(); return false;"
                          class="flex items-center space-x-3">

                        <input
                            type="text"
                            id="messageInput"
                            disabled
                            placeholder="Select merchant first..."
                            class="flex-1 bg-[#10142b] border border-[#1e264e] text-slate-200 rounded-xl px-5 py-3.5 outline-none text-xs font-mono focus:border-blue-500 transition shadow-inner">

                        <button
                            type="submit"
                            id="sendBtn"
                            disabled
                            class="bg-blue-600 hover:bg-blue-500 disabled:opacity-30 text-white px-6 h-[46px] rounded-xl flex items-center justify-center font-mono text-xs font-bold uppercase tracking-widest transition-all duration-300">

                            SEND

                        </button>

                    </form>

                </div>

            </div>

        </main>

    </div>

</div>

<script>

const adminEmail = "<%= sessionUserEmail %>";
let currentSelectedSellerEmail = null;
let socket; 

function initWebSocket() {
    try {
        const protocol = window.location.protocol === "https:" ? "wss://" : "ws://";
        const host = window.location.host;
        
        const wsUrl = protocol + host + "<%= request.getContextPath() %>/chat/" + encodeURIComponent(adminEmail);
        console.log("📡 Core Bridge Connecting to WebSocket:", wsUrl);
        
        socket = new WebSocket(wsUrl);

        socket.onopen = function() {
            console.log("✅ Pipeline Uplink Established Successfully!");
        };

        socket.onmessage = function(event) {
            try {
                const message = JSON.parse(event.data);
                const textContent = message.messageText || message.text;       
                const senderEmail = message.senderId;   
                const senderName = message.senderName || "Merchant";   

                if (!textContent) return;
                
                if (String(senderEmail).toLowerCase() === String(currentSelectedSellerEmail).toLowerCase()) {
                    appendMessage(senderName, textContent, "receiver");
                }
            } catch (err) {
                console.error("❌ Message parsing crash:", err);
            }
        };

        socket.onclose = function() {
            console.log("🔌 Connection closed. Reconnecting in 3 seconds...");
            setTimeout(initWebSocket, 3000); 
        };

    } catch (e) {
        console.error("🚨 WebSocket Init Error:", e);
    }
}

function selectSeller(email, element){
    currentSelectedSellerEmail = email;

    document.getElementById("chatWithHeader").innerText = "CONNECTED TO : " + email.toUpperCase();
    document.getElementById("messageInput").disabled = false;
    document.getElementById("sendBtn").disabled = false;
    document.getElementById("messageInput").focus();

    document.querySelectorAll(".merchant-node").forEach(node=>{
        node.classList.remove("bg-[#11152c]","border-[#1e254c]");
    });

    element.classList.add("bg-[#11152c]","border-[#1e254c]");

    const container = document.getElementById("chatContainer");
    container.innerHTML = '<div class="text-center text-slate-600 text-xs my-auto font-mono">--- Loading Chat Session History ---</div>';

    fetch("getChatHistory?adminEmail=" + encodeURIComponent(adminEmail) + "&sellerEmail=" + encodeURIComponent(email))
        .then(res => { if(!res.ok) throw new Error(); return res.json(); })
        .then(history => {
            container.innerHTML = "";
            if (!history || history.length === 0) {
                container.innerHTML = '<div class="text-center text-slate-600 text-xs my-auto font-mono">--- No past records found ---</div>';
            } else {
                history.forEach(msg => {
                    const sId = msg.senderId;
                    const textVal = msg.messageText || msg.text;
                    const sName = msg.senderName || "User";
                    const type = (String(sId).toLowerCase() === String(adminEmail).toLowerCase()) ? "sender" : "receiver";
                    appendMessage(sName, textVal, type);
                });
            }
        })
        .catch(() => {
            container.innerHTML = '<div class="text-center text-slate-600 text-xs my-auto font-mono">--- Ready to transmit messages ---</div>';
        });
}

function sendMessage(){
    const input = document.getElementById("messageInput");
    const text = input.value.trim();

    if(text === "") return;

    if (socket && socket.readyState === WebSocket.OPEN && currentSelectedSellerEmail) {
        const payload = {
            senderId: adminEmail,
            senderName: "Admin HQ",
            receiverId: currentSelectedSellerEmail,
            messageText: text
        };
        
        socket.send(JSON.stringify(payload)); 
        appendMessage("Admin", text, "sender");
        input.value = "";
        input.focus();
    } else {
        alert("⚠️ Real-time stream pipeline is offline. Retrying link...");
    }
}

function appendMessage(name, text, type){
    const container = document.getElementById("chatContainer");

    if(container.innerText.includes("Awaiting") || container.innerText.includes("Loading") || container.innerText.includes("No past records") || container.innerText.includes("Ready to transmit")){
        container.innerHTML = "";
    }

    const msgDiv = document.createElement("div");
    const time = new Date().toLocaleTimeString([],{ hour:'2-digit', minute:'2-digit' });

    if(type === "sender"){
        msgDiv.className = "flex justify-end mb-2";
        msgDiv.innerHTML =
            '<div class="max-w-[70%]">' +
                '<div class="bg-blue-600 text-white px-4 py-2 rounded-2xl rounded-tr-none">' +
                    '<p class="text-xs break-all">' + text + '</p>' +
                '</div>' +
                '<div class="text-[9px] text-slate-500 mt-1 text-right">' + time + '</div>' +
            '</div>';
    }else{
        msgDiv.className = "flex justify-start mb-2";
        msgDiv.innerHTML =
            '<div class="max-w-[70%]">' +
                '<div class="text-[10px] text-slate-400 mb-1 ml-1">' + name + '</div>' +
                '<div class="bg-[#11152d] border border-[#202853] text-slate-200 px-4 py-2 rounded-2xl rounded-tl-none">' +
                    '<p class="text-xs break-all">' + text + '</p>' +
                '</div>' +
                '<div class="text-[9px] text-slate-500 mt-1">' + time + '</span>' +
            '</div>';
    }

    container.appendChild(msgDiv);
    container.scrollTop = container.scrollHeight;
}

document.getElementById("merchantFilter").addEventListener("input", function(e){
    const keyword = e.target.value.toLowerCase();
    document.querySelectorAll(".merchant-node").forEach(node=>{
        if(node.innerText.toLowerCase().includes(keyword)){
            node.style.display = "flex";
        }else{
            node.style.display = "none";
        }
    });
});

initWebSocket();

</script>

</body>
</html>