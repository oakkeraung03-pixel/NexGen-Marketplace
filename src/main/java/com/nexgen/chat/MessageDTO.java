package com.nexgen.chat;

public class MessageDTO {
    private String senderId;
    private String senderName;
    private String receiverId;
    private String messageText; // 🎯 စာလုံးကြီးသေး သေချာကြည့်ပါ (T အကြီး)

    // Getters and Setters
    public String getSenderId() { return senderId; }
    public void setSenderId(String senderId) { this.senderId = senderId; }

    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }

    public String getReceiverId() { return receiverId; }
    public void setReceiverId(String receiverId) { this.receiverId = receiverId; }

    public String getMessageText() { return messageText; }
    public void setMessageText(String messageText) { this.messageText = messageText; }

    // လိုရမယ်ရ အရင်က ရေးခဲ့ဖူးတဲ့ getText() ခေါ်ရင်လည်း လွဲမသွားအောင် Backup ပေးထားမယ်
    public String getText() { return messageText; }
    public void setText(String text) { this.messageText = text; }
}