package com.takeout.dao;

import com.takeout.entity.Shop;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class ShopDao extends BaseDao {

    public int insert(Shop shop) {
        String sql = "INSERT INTO shop(seller_id, shop_name, shop_desc, shop_img, phone, address, status) VALUES(?,?,?,?,?,?,?)";
        return executeUpdate(sql, shop.getSellerId(), shop.getShopName(), shop.getShopDesc(),
                shop.getShopImg(), shop.getPhone(), shop.getAddress(), shop.getStatus());
    }

    public int update(Shop shop) {
        String sql = "UPDATE shop SET shop_name=?, shop_desc=?, phone=?, address=?, status=? WHERE id=?";
        return executeUpdate(sql, shop.getShopName(), shop.getShopDesc(), shop.getPhone(), shop.getAddress(), shop.getStatus(), shop.getId());
    }

    public int updateStatus(int id, int status) {
        String sql = "UPDATE shop SET status=? WHERE id=?";
        return executeUpdate(sql, status, id);
    }

    public Shop findById(int id) {
        String sql = "SELECT * FROM shop WHERE id = ?";
        return executeQueryOne(sql, this::mapShop, id);
    }

    public Shop findBySellerId(int sellerId) {
        String sql = "SELECT * FROM shop WHERE seller_id = ?";
        return executeQueryOne(sql, this::mapShop, sellerId);
    }

    public List<Shop> findAllOpen() {
        String sql = "SELECT * FROM shop WHERE status = 1 ORDER BY create_time DESC";
        return executeQuery(sql, this::mapShop);
    }

    public List<Shop> findAll() {
        String sql = "SELECT * FROM shop ORDER BY create_time DESC";
        return executeQuery(sql, this::mapShop);
    }

    private Shop mapShop(ResultSet rs) throws SQLException {
        Shop s = new Shop();
        s.setId(rs.getInt("id"));
        s.setSellerId(rs.getInt("seller_id"));
        s.setShopName(rs.getString("shop_name"));
        s.setShopDesc(rs.getString("shop_desc"));
        s.setShopImg(rs.getString("shop_img"));
        s.setPhone(rs.getString("phone"));
        s.setAddress(rs.getString("address"));
        s.setStatus(rs.getInt("status"));
        s.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        return s;
    }
}
