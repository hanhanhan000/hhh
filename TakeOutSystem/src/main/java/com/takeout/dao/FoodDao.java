package com.takeout.dao;

import com.takeout.entity.Food;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class FoodDao extends BaseDao {

    public int insert(Food food) {
        String sql = "INSERT INTO food(shop_id, food_name, category, price, stock, food_img, description, status) VALUES(?,?,?,?,?,?,?,?)";
        return executeUpdate(sql, food.getShopId(), food.getFoodName(), food.getCategory(),
                food.getPrice(), food.getStock(), food.getFoodImg(), food.getDescription(), food.getStatus());
    }

    public int update(Food food) {
        String sql = "UPDATE food SET food_name=?, category=?, price=?, stock=?, description=?, status=? WHERE id=?";
        return executeUpdate(sql, food.getFoodName(), food.getCategory(), food.getPrice(),
                food.getStock(), food.getDescription(), food.getStatus(), food.getId());
    }

    public int updateStatus(int id, int status) {
        String sql = "UPDATE food SET status=? WHERE id=?";
        return executeUpdate(sql, status, id);
    }

    public int delete(int id) {
        String sql = "DELETE FROM food WHERE id=?";
        return executeUpdate(sql, id);
    }

    public Food findById(int id) {
        String sql = "SELECT * FROM food WHERE id = ?";
        return executeQueryOne(sql, this::mapFood, id);
    }

    public List<Food> findByShopId(int shopId) {
        String sql = "SELECT * FROM food WHERE shop_id = ? ORDER BY create_time DESC";
        return executeQuery(sql, this::mapFood, shopId);
    }

    public List<Food> findOnShelfByShopId(int shopId) {
        String sql = "SELECT * FROM food WHERE shop_id = ? AND status = 1 ORDER BY create_time DESC";
        return executeQuery(sql, this::mapFood, shopId);
    }

    private Food mapFood(ResultSet rs) throws SQLException {
        Food f = new Food();
        f.setId(rs.getInt("id"));
        f.setShopId(rs.getInt("shop_id"));
        f.setFoodName(rs.getString("food_name"));
        f.setCategory(rs.getString("category"));
        f.setPrice(rs.getDouble("price"));
        f.setStock(rs.getInt("stock"));
        f.setFoodImg(rs.getString("food_img"));
        f.setDescription(rs.getString("description"));
        f.setStatus(rs.getInt("status"));
        f.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        return f;
    }
}
