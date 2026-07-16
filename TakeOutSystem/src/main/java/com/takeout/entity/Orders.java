package com.takeout.entity;

import java.time.LocalDateTime;

public class Orders {
    private int id;
    private String orderNo;
    private int userId;
    private int shopId;
    private int addressId;
    private double totalPrice;
    private int status; // 0-待付款 1-待接单 2-配送中 3-已完成 4-已取消
    private LocalDateTime createTime;
    private LocalDateTime payTime;
    // 关联字段
    private String shopName;
    private String contactName;
    private String contactPhone;
    private String addressDetail;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getOrderNo() { return orderNo; }
    public void setOrderNo(String orderNo) { this.orderNo = orderNo; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public int getShopId() { return shopId; }
    public void setShopId(int shopId) { this.shopId = shopId; }
    public int getAddressId() { return addressId; }
    public void setAddressId(int addressId) { this.addressId = addressId; }
    public double getTotalPrice() { return totalPrice; }
    public void setTotalPrice(double totalPrice) { this.totalPrice = totalPrice; }
    public int getStatus() { return status; }
    public void setStatus(int status) { this.status = status; }
    public LocalDateTime getCreateTime() { return createTime; }
    public void setCreateTime(LocalDateTime createTime) { this.createTime = createTime; }
    public LocalDateTime getPayTime() { return payTime; }
    public void setPayTime(LocalDateTime payTime) { this.payTime = payTime; }
    public String getShopName() { return shopName; }
    public void setShopName(String shopName) { this.shopName = shopName; }
    public String getContactName() { return contactName; }
    public void setContactName(String contactName) { this.contactName = contactName; }
    public String getContactPhone() { return contactPhone; }
    public void setContactPhone(String contactPhone) { this.contactPhone = contactPhone; }
    public String getAddressDetail() { return addressDetail; }
    public void setAddressDetail(String addressDetail) { this.addressDetail = addressDetail; }

    public String getStatusName() {
        switch (status) {
            case 0: return "待付款";
            case 1: return "待接单";
            case 2: return "配送中";
            case 3: return "已完成";
            case 4: return "已取消";
            default: return "未知";
        }
    }
}
