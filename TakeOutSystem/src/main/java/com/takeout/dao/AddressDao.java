package com.takeout.dao;

import com.takeout.entity.Address;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class AddressDao extends BaseDao {

    public int insert(Address address) {
        String sql = "INSERT INTO address(user_id, contact_name, contact_phone, detail, is_default) VALUES(?,?,?,?,?)";
        return executeUpdate(sql, address.getUserId(), address.getContactName(), address.getContactPhone(), address.getDetail(), address.getIsDefault());
    }

    public int update(Address address) {
        String sql = "UPDATE address SET contact_name=?, contact_phone=?, detail=?, is_default=? WHERE id=?";
        return executeUpdate(sql, address.getContactName(), address.getContactPhone(), address.getDetail(), address.getIsDefault(), address.getId());
    }

    public int delete(int id) {
        String sql = "DELETE FROM address WHERE id=?";
        return executeUpdate(sql, id);
    }

    public int clearDefault(int userId) {
        String sql = "UPDATE address SET is_default=0 WHERE user_id=?";
        return executeUpdate(sql, userId);
    }

    public Address findById(int id) {
        String sql = "SELECT * FROM address WHERE id=?";
        return executeQueryOne(sql, this::mapAddress, id);
    }

    public List<Address> findByUserId(int userId) {
        String sql = "SELECT * FROM address WHERE user_id=? ORDER BY is_default DESC, create_time DESC";
        return executeQuery(sql, this::mapAddress, userId);
    }

    public Address findDefault(int userId) {
        String sql = "SELECT * FROM address WHERE user_id=? AND is_default=1 LIMIT 1";
        return executeQueryOne(sql, this::mapAddress, userId);
    }

    private Address mapAddress(ResultSet rs) throws SQLException {
        Address a = new Address();
        a.setId(rs.getInt("id"));
        a.setUserId(rs.getInt("user_id"));
        a.setContactName(rs.getString("contact_name"));
        a.setContactPhone(rs.getString("contact_phone"));
        a.setDetail(rs.getString("detail"));
        a.setIsDefault(rs.getInt("is_default"));
        a.setCreateTime(rs.getObject("create_time", LocalDateTime.class));
        return a;
    }
}
