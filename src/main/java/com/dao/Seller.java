package com.dao;

public class Seller {
	private String username;
	private String email;
	private String password_hash;
	private String role;
	private String profile_image;


	public String getName() {
		return username;
	}
	public Seller(String username, String email, String password_hash, String role,String profile_image) {
		super();
		this.username = username;
		this.email = email;
		this.password_hash = password_hash;
		this.role = role;
		this.profile_image = profile_image;
	}
	public void setName(String name) {
		this.username = name;
	}
	public String getEmail() {
		return email;
	}
	public void setEmail(String email) {
		this.email = email;
	}
	public String getPassword() {
		return password_hash;
	}
	public void setPassword(String password) {
		this.password_hash = password;
	}
	public String getRole() {
		return role;
	}
	public void setRole(String role) {
		this.role = role;
	}
	public String getProfile_image() {
		return profile_image;
	}
	public void setProfile_image(String profile_image) {
		this.profile_image = profile_image;
	}

}
