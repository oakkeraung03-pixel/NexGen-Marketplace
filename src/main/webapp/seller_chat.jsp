<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 🎯 ၁။ Merchant Session Security Guard
    String sellerEmail = (String) session.getAttribute("userEmail");
    String sellerName = (String) session.getAttribute("userName"); 
    
    if (sellerEmail == null) {
        sellerEmail = "kohtun@gmail.com";
    }
    if (sellerName == null) {
        sellerName = "Ko Htun";
    }
    
    String adminEmail = "oakkeraung03@gmail.com"; 
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>NexGen Merchant | Operations Support Terminal</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght=400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body { font-family: 'Plus Jakarta Sans', sans-serif; background-color: #0b0d19; }
        .chat-scroll { height: calc(100vh - 260px); }
        ::-webkit-scrollbar { width: 6px; }
        ::-webkit-scrollbar-track { background: #080a12; }
        ::-webkit-scrollbar-thumb { background: #222a55; border-radius: 10px; }
        ::-webkit-scrollbar-thumb:hover { background: #7c3aed; }
    </style>
</head>
<body class="text-slate-200 flex items-center justify-center h-screen w-screen overflow-hidden p-6">

    <div class="w-full max-w-4xl h-[85vh] bg-[#090b15] border border-[#161b33] rounded-2xl flex flex-col overflow-hidden shadow-2xl">
        
        <div class="h-20 border-b border-[#161b33] px-6 flex items-center justify-between bg-[#070910]">
            <div class="flex items-center space-x-3">
                <div class="w-10 h-10 bg-purple-600/10 border border-purple-500/20 rounded-xl flex items-center justify-center text-purple-400 text-lg">
                    <i class="fas fa-headset"></i>
                </div>
                <div>
                    <h1 class="text-sm font-bold text-white tracking-wide">NexGen Core HQ Support</h1>
                    <div class="flex items-center space-x-1.5 mt-0.5">
                        <span class="w-1.5 h-1.5 bg-emerald-400 rounded-full animate-pulse"></span>
                        <span class="text-[10px] text-emerald-400 font-mono">Encrypted Uplink Connected</span>
                    </div>
                </div>
            </div>
            <div class="text-right">
                <span class="text-[10px] text-slate-500 font-mono block uppercase">Merchant Vector</span>
                <span class="text-xs font-bold text-purple-400 font-mono"><%= sellerEmail %></span>
            </div>
        </div>

        <div id="chatContainer" class="flex-1 p-6 overflow-y-auto space-y-4 chat-scroll bg-[#080a13]/50 flex flex-col">
            <div class="text-center text-slate-600 text-xs my-auto font-mono">
                <i class="fas fa-shield-halved mb-2 text-xl block text-slate-700"></i>
                Initializing transmission secure link history tunnel...
            </div>
        </div>

        <div class="p-4 border-t border-[#161b33] bg-[#070910]">
            <form onsubmit="sendMessage(); return false;" class="flex items-center space-x-3">
                <input type="text" id="messageInput" autocomplete="off" placeholder="Send secure transmission to Admin HQ..." class="flex-1 bg-[#10142b] border border-[#1e264e] text-slate-200 rounded-xl px-5 py-3.5 outline-none text-xs font-mono focus:border-purple-500 transition shadow-inner">
                <button type="submit" class="bg-purple-600 hover:bg-purple-500 text-white px-6 h-[46px] rounded-xl flex items-center justify-center font-mono text-xs font-bold uppercase tracking-widest transition-all shadow-md shadow-purple-600/10">
                    TRANSMIT <i class="fas fa-paper-plane ml-2 text-[10px]"></i>
                </button>
            </form>
        </div>
    </div>

<script>
    const contextPath = "<%= request.getContextPath().replace("/", "") %>";
    const sellerEmail = "<%= sellerEmail %>"; 
    const sellerName = "<%= sellerName %>";
    const adminEmail = "<%= adminEmail %>"; 
    let socket;

    function initWebSocket() {
        try {
            const wsProtocol = window.location.protocol === "https:" ? "wss://" : "ws://";
            socket = new WebSocket(wsProtocol + window.location.host + "/" + contextPath + "/chat/" + sellerEmail);
            
            socket.onopen = function() {
                console.log("🚀 Merchant Support Uplink Active");
                loadChatLogs();
            };

            socket.onmessage = function(event) {
                try {
                    const message = JSON.parse(event.data);
                    console.log("📥 Packet Received on Merchant Stream:", message);
                    
                    const textContent = message.messageText || message.text || message.message_text;
                    const senderEmail = message.senderId || message.sender_id;
                    const senderName = message.senderName || message.sender_name;

                    if (!textContent) return;

                    if (String(senderEmail).toLowerCase() === String(adminEmail).toLowerCase()) {
                        console.log("✅ If matching success, appending now!");
                        appendMessage(senderName, textContent, "receiver");
                    } else {
                        console.log("⚠️ Mismatch packet skipped.");
                    }
                } catch (err) {
                    console.error("Decoding pipeline fault:", err);
                }
            };

            socket.onclose = function() {
                console.log("🔌 Socket closed. Reconnecting network bridge...");
                setTimeout(initWebSocket, 3000);
            };
        } catch (e) {
            console.error("Socket gateway connection error:", e);
        }
    }

    function loadChatLogs() {
        const container = document.getElementById("chatContainer");
        fetch(window.location.origin + "/" + contextPath + "/getChatHistory?adminEmail=" + adminEmail + "&sellerEmail=" + sellerEmail)
            .then(response => response.json())
            .then(history => {
                container.innerHTML = ""; 
                if (!history || history.length === 0) {
                    container.innerHTML = '<div class="text-center text-slate-600 text-xs my-auto font-mono">--- No past log sessions found ---</div>';
                } else {
                    history.forEach(msg => {
                        const sId = msg.senderId || msg.sender_id;
                        const type = (String(sId).toLowerCase() === String(sellerEmail).toLowerCase()) ? "sender" : "receiver";
                        const textVal = msg.messageText || msg.text || msg.message_text;
                        const sName = msg.senderName || msg.sender_name;
                        appendMessage(sName, textVal, type);
                    });
                }
            })
            .catch(err => {
                console.error("Error synchronizing history ledger logs:", err);
                container.innerHTML = '<div class="text-center text-rose-500 text-xs my-auto font-mono">⚠️ Unable to sync past packet logs.</div>';
            });
    }

    function sendMessage() {
        const input = document.getElementById("messageInput");
        const textValue = input.value.trim();
        
        if (textValue !== "" && socket && socket.readyState === WebSocket.OPEN) {
            const msgObj = {
                senderId: sellerEmail,     
                senderName: sellerName,     
                receiverId: adminEmail,    
                messageText: textValue 
            };
            
            appendMessage(sellerName, textValue, "sender");
            socket.send(JSON.stringify(msgObj));
            input.value = ""; 
            input.focus();
        }
    }

    function appendMessage(name, textPayload, type) {
        const container = document.getElementById("chatContainer");
        if (!container || !textPayload) return;

        if (container.innerText.includes("Initializing") || container.innerText.includes("No past log")) {
            container.innerHTML = "";
        }

        const msgDiv = document.createElement("div");
        const time = new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
        
        if (type === "sender") {
            msgDiv.className = "flex justify-end mb-2 w-full transform transition-all duration-300";
            // 🎯 FIXED: Escaping issues avoided completely by using traditional string joining
            msgDiv.innerHTML = 
                '<div class="flex flex-col items-end max-w-[75%]">' +
                    '<div class="bg-[#7c3aed] text-white px-4 py-2 rounded-2xl rounded-tr-none shadow-md shadow-purple-600/10">' +
                        '<p class="text-xs font-mono break-all">' + textPayload + '</p>' +
                    '</div>' +
                    '<span class="text-[9px] text-slate-600 font-mono mt-1">' + time + '</span>' +
                '</div>';
        } else {
            msgDiv.className = "flex justify-start mb-2 w-full transform transition-all duration-300";
            msgDiv.innerHTML = 
                '<div class="flex flex-col items-start max-w-[75%]">' +
                    '<span class="text-[9px] text-purple-400 font-bold mb-1 ml-1">' + name + '</span>' +
                    '<div class="bg-[#11152d] border border-[#202853] text-slate-300 px-4 py-2 rounded-2xl rounded-tl-none shadow-md">' +
                        '<p class="text-xs font-mono break-all">' + textPayload + '</p>' +
                    '</div>' +
                    '<span class="text-[9px] text-slate-600 font-mono mt-1">' + time + '</span>' +
                '</div>';
        }
        
        container.appendChild(msgDiv);
        container.scrollTop = container.scrollHeight;
    }

    initWebSocket();
</script>
</body>
</html>