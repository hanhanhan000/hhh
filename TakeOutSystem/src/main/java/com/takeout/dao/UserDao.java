package com.takeout.dao;

import com.takeout.entity.User;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;

public class UserDao extends BaseDao {

    public int insert(User user) {
        String sql = "INSERT INTO user(username, password, phone, role) VALUES(?,?,?,?)";
        return executeUpdate(sql, user.getUsername(), user.getPassword(), user.getPhone(), user.getRole());
    }

    public User findByUsername(String username) {
        String sql = "SELECT * FROM user WHERE username = ?";
        return executeQueryOne(sql, this::mapUser, username);
    }

    public User findById(int id) {
        String sql = "SELECT * FROM user WHERE id = ?";
        return executeQueryOne(sql, this::mapUser, id);
    }

    public int updatePhone(int id, String phone) {
        String sql = "UPDATE user SET phone = ? WHERE id = ?";
        return executeUpdate(sql, phone, id);
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setPhone(rs.getString("phone"));
        u.setRole(rs.getInt("role"));
        u.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        return u;
    }
}
