package com.takeout.dao;

import com.takeout.entity.User;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class UserDao extends BaseDao {

    public int insert(User user) {
        String sql = "INSERT INTO user(username, password, phone, role, status) VALUES(?,?,?,?,?)";
        return executeUpdate(sql, user.getUsername(), user.getPassword(), user.getPhone(), user.getRole(), user.getStatus());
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

    // ===== 管理员审批相关 =====

    /** 查询所有待审核的卖家 */
    public List<User> findPendingSellers() {
        String sql = "SELECT * FROM user WHERE role = 1 AND status = 0 ORDER BY create_time DESC";
        return executeQuery(sql, this::mapUser);
    }

    /** 查询所有卖家（含审核状态） */
    public List<User> findAllSellers() {
        String sql = "SELECT * FROM user WHERE role = 1 ORDER BY create_time DESC";
        return executeQuery(sql, this::mapUser);
    }

    /** 更新用户审核状态 */
    public int updateStatus(int id, int status) {
        String sql = "UPDATE user SET status = ? WHERE id = ?";
        return executeUpdate(sql, status, id);
    }

    /** 统计待审核卖家数量 */
    public int countPendingSellers() {
        String sql = "SELECT COUNT(*) FROM user WHERE role = 1 AND status = 0";
        List<Integer> result = executeQuery(sql, rs -> rs.getInt(1));
        return result.isEmpty() ? 0 : result.get(0);
    }

    private User mapUser(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setPhone(rs.getString("phone"));
        u.setRole(rs.getInt("role"));
        u.setStatus(rs.getInt("status"));
        u.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        return u;
    }
}
