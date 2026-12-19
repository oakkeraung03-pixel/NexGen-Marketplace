package com.nexgen.model;

public class CartItem {
    private Product product;
    private int quantity;
    private int sellerId;

    public CartItem() {
    }

    public CartItem(Product product, int quantity) {
        this.product = product;
        this.quantity = quantity;
    }

    public int getSellerId() {
        return sellerId;
    }
    public void setSellerId(int sellerId) {
        this.sellerId = sellerId;
    }


    public Product getProduct() {
        return product;
    }

    public void setProduct(Product product) {
        this.product = product;
    }

    // 🎯 FIX 3: ဒီ method လေးကို ထည့်ပေးလိုက်ပါ
    public int getProductId() {
        if (this.product != null) {
            return this.product.getId(); // Product class ထဲက getId() ကို ခေါ်သုံးခြင်း
        }
        return 0;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public double getPrice() {
        if (this.product != null) {
            return this.product.getPrice();
        }
        return 0.0;
    }
}