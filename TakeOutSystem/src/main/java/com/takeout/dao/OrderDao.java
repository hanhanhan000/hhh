package com.takeout.dao;

import com.takeout.entity.Orders;
import com.takeout.entity.OrderItem;
import com.takeout.util.DBUtil;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.List;

public class OrderDao extends BaseDao {

    // 插入订单主表，返回自增ID
    public int insert(Orders order) {
        String sql = "INSERT INTO orders(order_no, user_id, shop_id, address_id, total_price, status) VALUES(?,?,?,?,?,?)";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setObject(1, order.getOrderNo());
            ps.setObject(2, order.getUserId());
            ps.setObject(3, order.getShopId());
            ps.setObject(4, order.getAddressId());
            ps.setObject(5, order.getTotalPrice());
            ps.setObject(6, order.getStatus());
            ps.executeUpdate();
            rs = ps.getGeneratedKeys();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, ps, rs);
        }
        return 0;
    }

    // 插入订单详情
    public int insertItem(OrderItem item) {
        String sql = "INSERT INTO order_item(order_id, food_id, food_name, price, quantity, subtotal) VALUES(?,?,?,?,?,?)";
        return executeUpdate(sql, item.getOrderId(), item.getFoodId(), item.getFoodName(),
                item.getPrice(), item.getQuantity(), item.getSubtotal());
    }

    // 更新订单状态
    public int updateStatus(int orderId, int status) {
        String sql = "UPDATE orders SET status=? WHERE id=?";
        return executeUpdate(sql, status, orderId);
    }

    public int updatePayTime(int orderId) {
        String sql = "UPDATE orders SET pay_time=NOW(), status=1 WHERE id=?";
        return executeUpdate(sql, orderId);
    }

    // 买家查询自己的订单
    public List<Orders> findByUserId(int userId) {
        String sql = "SELECT o.*, s.shop_name FROM orders o JOIN shop s ON o.shop_id = s.id WHERE o.user_id=? ORDER BY o.create_time DESC";
        return executeQuery(sql, this::mapOrdersWithShop, userId);
    }

    // 卖家查询自己店铺的订单
    public List<Orders> findByShopId(int shopId) {
        String sql = "SELECT o.*, s.shop_name FROM orders o JOIN shop s ON o.shop_id = s.id WHERE o.shop_id=? ORDER BY o.create_time DESC";
        return executeQuery(sql, this::mapOrdersWithShop, shopId);
    }

    // 查询订单详情（含地址信息）
    public Orders findById(int id) {
        String sql = "SELECT o.*, s.shop_name, a.contact_name, a.contact_phone, a.detail address_detail FROM orders o " +
                "JOIN shop s ON o.shop_id = s.id LEFT JOIN address a ON o.address_id = a.id WHERE o.id=?";
        return executeQueryOne(sql, rs -> {
            Orders o = new Orders();
            o.setId(rs.getInt("id"));
            o.setOrderNo(rs.getString("order_no"));
            o.setUserId(rs.getInt("user_id"));
            o.setShopId(rs.getInt("shop_id"));
            o.setAddressId(rs.getInt("address_id"));
            o.setTotalPrice(rs.getDouble("total_price"));
            o.setStatus(rs.getInt("status"));
            o.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
            o.setPayTime(rs.getObject("pay_time", LocalDateTime.class));
            o.setShopName(rs.getString("shop_name"));
            o.setContactName(rs.getString("contact_name"));
            o.setContactPhone(rs.getString("contact_phone"));
            o.setAddressDetail(rs.getString("address_detail"));
            return o;
        }, id);
    }

    // 查询订单包含的菜品
    public List<OrderItem> findItemsByOrderId(int orderId) {
        String sql = "SELECT * FROM order_item WHERE order_id=?";
        return executeQuery(sql, rs -> {
            OrderItem item = new OrderItem();
            item.setId(rs.getInt("id"));
            item.setOrderId(rs.getInt("order_id"));
            item.setFoodId(rs.getInt("food_id"));
            item.setFoodName(rs.getString("food_name"));
            item.setPrice(rs.getDouble("price"));
            item.setQuantity(rs.getInt("quantity"));
            item.setSubtotal(rs.getDouble("subtotal"));
            return item;
        }, orderId);
    }

    private Orders mapOrdersWithShop(ResultSet rs) throws SQLException {
        Orders o = new Orders();
        o.setId(rs.getInt("id"));
        o.setOrderNo(rs.getString("order_no"));
        o.setUserId(rs.getInt("user_id"));
        o.setShopId(rs.getInt("shop_id"));
        o.setAddressId(rs.getInt("address_id"));
        o.setTotalPrice(rs.getDouble("total_price"));
        o.setStatus(rs.getInt("status"));
        o.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        o.setPayTime(rs.getObject("pay_time", LocalDateTime.class));
        o.setShopName(rs.getString("shop_name"));
        return o;
    }
}
