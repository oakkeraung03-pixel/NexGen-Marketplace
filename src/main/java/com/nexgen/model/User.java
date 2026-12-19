package com.nexgen.model;

public class User {
    private int id;
    private String username;
    private String email;
    private String password;
    private String role;
    // Customer အတွက် အပိုပါမယ့် field များ
    private String phone;
    private String address;

    // Default Constructor
    public User() {}

    // Getters and Setters (ညာဘက်နှိပ်ပြီး Source > Generate Getters and Setters နဲ့ ထုတ်လို့ရတယ်)
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
}