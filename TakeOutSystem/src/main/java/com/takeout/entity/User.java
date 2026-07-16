package com.takeout.entity;

import java.time.LocalDateTime;

public class User {
    private int id;
    private String username;
    private String password;
    private String phone;
    private int role; // 0-买家 1-卖家
    private LocalDateTime createTime;

    public User() {}
    public User(int id, String username, String password, String phone, int role, LocalDateTime createTime) {
        this.id = id; this.username = username; this.password = password;
        this.phone = phone; this.role = role; this.createTime = createTime;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public int getRole() { return role; }
    public void setRole(int role) { this.role = role; }
    public LocalDateTime getCreateTime() { return createTime; }
    public void setCreateTime(LocalDateTime createTime) { this.createTime = createTime; }

    public String getRoleName() { return role == 0 ? "买家" : "卖家"; }
}
