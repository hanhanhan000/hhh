package com.takeout.entity;

import java.time.LocalDateTime;

public class Shop {
    private int id;
    private int sellerId;
    private String shopName;
    private String shopDesc;
    private String shopImg;
    private String phone;
    private String address;
    private int status;
    private LocalDateTime createTime;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getSellerId() { return sellerId; }
    public void setSellerId(int sellerId) { this.sellerId = sellerId; }
    public String getShopName() { return shopName; }
    public void setShopName(String shopName) { this.shopName = shopName; }
    public String getShopDesc() { return shopDesc; }
    public void setShopDesc(String shopDesc) { this.shopDesc = shopDesc; }
    public String getShopImg() { return shopImg; }
    public void setShopImg(String shopImg) { this.shopImg = shopImg; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }
    public LocalDateTime getCreateTime() { return createTime; }
    public void setCreateTime(LocalDateTime createTime) { this.createTime = createTime; }
    public String getStatusName() { return status == 1 ? "营业中" : "已打烊"; }
}