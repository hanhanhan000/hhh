package com.takeout.dao;

import com.takeout.entity.Cart;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class CartDao extends BaseDao {

    public int insert(Cart cart) {
        String sql = "INSERT INTO cart(user_id, food_id, shop_id, quantity) VALUES(?,?,?,?)";
        return executeUpdate(sql, cart.getUserId(), cart.getFoodId(), cart.getShopId(), cart.getQuantity());
    }

    public int updateQuantity(int id, int quantity) {
        String sql = "UPDATE cart SET quantity=? WHERE id=?";
        return executeUpdate(sql, quantity, id);
    }

    public int delete(int id) {
        String sql = "DELETE FROM cart WHERE id=?";
        return executeUpdate(sql, id);
    }

    public int clearByUser(int userId) {
        String sql = "DELETE FROM cart WHERE user_id=?";
        return executeUpdate(sql, userId);
    }

    public Cart findByUserAndFood(int userId, int foodId) {
        String sql = "SELECT * FROM cart WHERE user_id=? AND food_id=?";
        return executeQueryOne(sql, this::mapCart, userId, foodId);
    }

    public List<Cart> findByUserId(int userId) {
        String sql = "SELECT c.*, f.food_name, f.price, f.food_img FROM cart c " +
                "JOIN food f ON c.food_id = f.id WHERE c.user_id = ? ORDER BY c.create_time DESC";
        return executeQuery(sql, this::mapCartWithFood, userId);
    }

    private Cart mapCart(ResultSet rs) throws SQLException {
        Cart c = new Cart();
        c.setId(rs.getInt("id"));
        c.setUserId(rs.getInt("user_id"));
        c.setFoodId(rs.getInt("food_id"));
        c.setShopId(rs.getInt("shop_id"));
        c.setQuantity(rs.getInt("quantity"));
        c.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        return c;
    }

    private Cart mapCartWithFood(ResultSet rs) throws SQLException {
        Cart c = mapCart(rs);
        c.setFoodName(rs.getString("food_name"));
        c.setPrice(rs.getDouble("price"));
        c.setFoodImg(rs.getString("food_img"));
        return c;
    }
}
