package com.nexgen.chat;

import java.io.IOException;
import java.sql.Connection;
//import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import com.nexgen.util.DBConnection;

import com.google.gson.Gson;

import jakarta.websocket.OnClose;
import jakarta.websocket.OnError;
import jakarta.websocket.OnMessage;
import jakarta.websocket.OnOpen;
import jakarta.websocket.Session;
import jakarta.websocket.server.PathParam;
import jakarta.websocket.server.ServerEndpoint;

@ServerEndpoint("/chat/{userEmail}")
public class ChatServer {

    private static final Map<String, Session> sessions = new ConcurrentHashMap<>();
    private static final Gson gson = new Gson();

    @OnOpen
    public void onOpen(Session session, @PathParam("userEmail") String userEmail) {
        if (userEmail != null && !userEmail.trim().isEmpty()) {
            sessions.put(userEmail, session);
            System.out.println("🚀 Secure Network Terminal Bridged for: " + userEmail);
        }
    }

    @OnMessage
    public void onMessage(String messageJson, Session session) throws IOException {
        System.out.println("📥 Incoming Stream JSON: " + messageJson);

        MessageDTO msg = gson.fromJson(messageJson, MessageDTO.class);
        if (msg == null) return;

        String senderEmail = msg.getSenderId();
        String receiverEmail = msg.getReceiverId();
        String senderName = msg.getSenderName();
        String chatText = msg.getMessageText(); // 🎯 Variable Alignment Fix

        // 1. ASYNCHRONOUS DATABASE WRITER
        String sql = "INSERT INTO chats (sender_email, receiver_email, sender_name, message_text) VALUES (?, ?, ?, ?)";
        try {
            // 🎯 TOMCAT WEBSOCKET DRIVER FIX: Driver Class ကို အတိအလင်း Load လုပ်ပေးခြင်း
        	try (Connection conn = DBConnection.getConnection();
        		     PreparedStatement pstmt = conn.prepareStatement(sql)) {

                pstmt.setString(1, senderEmail);
                pstmt.setString(2, receiverEmail);
                pstmt.setString(3, senderName);
                pstmt.setString(4, chatText); // 🎯 Bug Fix: Variable လွဲမှားမှုကို ပြင်ဆင်ခြင်း

                pstmt.executeUpdate();
                System.out.println("💾 Transaction Committed to Core Ledger.");
            }
        } catch (Exception e) {
            System.out.println("❌ [DATABASE_WRITE_ERROR] " + e.getMessage());
            e.printStackTrace();
        }

        // 2. REAL-TIME DISPATCH ROUTER
        String outboundJson = gson.toJson(msg);

        // Receiver ဆီ ပို့မယ် (လက်ခံမယ့်သူ Online ရှိမှ ပို့ပေးမည်)
        Session receiverSession = sessions.get(receiverEmail);
        if (receiverSession != null && receiverSession.isOpen()) {
            receiverSession.getBasicRemote().sendText(outboundJson);
            System.out.println("⚡ Real-time Packet Dispatched to Route: " + receiverEmail);
        } else {
            System.out.println("💤 Receiver [" + receiverEmail + "] is Offline. Message saved to DB.");
        }

        // 🎯 UX FIX: Frontend `sendMessage()` က UI မှာ တင်ပြီးသားဖြစ်လို့
        // ဆာဗာကနေ ကိုယ့်ဆီ စာပြန်တွန်း (Echo) စရာ မလိုတော့ပါဘူး။ ၎င်းလိုင်းကို ဖြတ်လိုက်ပါပြီ။
    }

    @OnClose
    public void onClose(Session session, @PathParam("userEmail") String userEmail) {
        if (userEmail != null) {
            sessions.remove(userEmail);
            System.out.println("🔌 Secure Network Terminal Disconnected: " + userEmail);
        }
    }

    @OnError
    public void onError(Session session, Throwable throwable) {
        System.out.println("⚠️ [TERMINAL_STREAM_EXCEPTION] " + throwable.getMessage());
    }
}