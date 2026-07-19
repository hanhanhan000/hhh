package com.takeout.entity;

import java.time.LocalDateTime;

public class User {
    private int id;
    private String username;
    private String password;
    private String phone;
    private int role; // 0-买家 1-卖家 2-管理员
    private int status; // 0-待审核 1-已通过 2-已拒绝
    private LocalDateTime createTime;

    public User() {}
    public User(int id, String username, String password, String phone, int role, int status, LocalDateTime createTime) {
        this.id = id; this.username = username; this.password = password;
        this.phone = phone; this.role = role; this.status = status; this.createTime = createTime;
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
    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }
    public LocalDateTime getCreateTime() { return createTime; }
    public void setCreateTime(LocalDateTime createTime) { this.createTime = createTime; }

    public String getRoleName() {
        switch (role) {
            case 0: return "买家";
            case 1: return "卖家";
            case 2: return "管理员";
            default: return "未知";
        }
    }

    public String getStatusName() {
        switch (status) {
            case 0: return "待审核";
            case 1: return "已通过";
            case 2: return "已拒绝";
            default: return "未知";
        }
    }
}
