package com.nexgen.model;

public class Order {
    private int orderId;
    private int customerId;
    private double totalAmount;
    private String escrowStatus;
    private String orderStatus;
    private String customerEmail;

    // 🛑 ဒီ field အသစ် 2 ခု ထည့်ပါ
    private int sellerId;
    private String sellerName;
    private String shopName;

    private String shippingInfoStatus;
    private String paymentStatus;
    private String productName;
    private int quantity;

    public Order() {}

    // Getters and Setters
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public String getShopName() { return shopName; }
    public void setShopName(String shopName) { this.shopName = shopName; }
    public int getOrderId() { return orderId; }
    public void setOrderId(int orderId) { this.orderId = orderId; }
    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }
    public double getTotalAmount() { return totalAmount; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    public String getEscrowStatus() { return escrowStatus; }
    public void setEscrowStatus(String escrowStatus) { this.escrowStatus = escrowStatus; }
    public String getOrderStatus() { return orderStatus; }
    public void setOrderStatus(String orderStatus) { this.orderStatus = orderStatus; }
    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }

    public String getShippingInfoStatus() { return shippingInfoStatus; }
    public void setShippingInfoStatus(String shippingInfoStatus) { this.shippingInfoStatus = shippingInfoStatus; }
    public String getPaymentStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }

    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }

    // 🛑 ဒီ method အသစ်တွေကို ထည့်ပေးပါ
    public int getSellerId() { return sellerId; }
    public void setSellerId(int sellerId) { this.sellerId = sellerId; }

    public String getSellerName() { return sellerName; }
    public void setSellerName(String sellerName) { this.sellerName = sellerName; }
}