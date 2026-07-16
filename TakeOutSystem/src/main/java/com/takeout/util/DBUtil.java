package com.takeout.util;

import java.sql.*;

/**
 * 数据库连接工具类
 * 支持 Railway 环境变量（部署时自动读取），本地开发时使用默认值
 *
 * Railway MySQL 环境变量:
 *   MYSQLHOST, MYSQLPORT, MYSQLDATABASE, MYSQLUSER, MYSQLPASSWORD
 *   MYSQL_URL (完整 JDBC URL, 优先级最高)
 */
public class DBUtil {
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    private static final String URL;
    private static final String USER;
    private static final String PASSWORD;

    static {
        // Railway 环境变量: MYSQL_URL > MYSQLHOST + MYSQLPORT + MYSQLDATABASE + MYSQLUSER + MYSQLPASSWORD
        String mysqlUrl = System.getenv("MYSQL_URL");
        if (mysqlUrl != null && !mysqlUrl.isEmpty()) {
            URL = mysqlUrl;
            USER = System.getenv("MYSQLUSER") != null ? System.getenv("MYSQLUSER") : "root";
            PASSWORD = System.getenv("MYSQLPASSWORD") != null ? System.getenv("MYSQLPASSWORD") : "123456";
        } else {
            String host = System.getenv("MYSQLHOST");
            if (host != null && !host.isEmpty()) {
                String port = System.getenv("MYSQLPORT");
                if (port == null || port.isEmpty()) port = "3306";
                String db = System.getenv("MYSQLDATABASE");
                if (db == null || db.isEmpty()) db = "takeout";
                USER = System.getenv("MYSQLUSER") != null ? System.getenv("MYSQLUSER") : "root";
                PASSWORD = System.getenv("MYSQLPASSWORD") != null ? System.getenv("MYSQLPASSWORD") : "123456";
                URL = "jdbc:mysql://" + host + ":" + port + "/" + db
                        + "?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai";
            } else {
                // 本地开发默认值
                URL = "jdbc:mysql://localhost:3306/takeout"
                        + "?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Shanghai";
                USER = "root";
                PASSWORD = "123456";
            }
        }

        try {
            Class.forName(DRIVER);
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static void close(Connection conn, Statement stmt, ResultSet rs) {
        try { if (rs != null) rs.close(); } catch (SQLException e) { e.printStackTrace(); }
        try { if (stmt != null) stmt.close(); } catch (SQLException e) { e.printStackTrace(); }
        try { if (conn != null) conn.close(); } catch (SQLException e) { e.printStackTrace(); }
    }

    public static void close(Connection conn, Statement stmt) {
        close(conn, stmt, null);
    }
}
