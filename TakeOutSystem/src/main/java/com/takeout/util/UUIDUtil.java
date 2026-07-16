package com.takeout.util;

import java.util.UUID;

/**
 * 生成唯一订单编号工具类
 */
public class UUIDUtil {
    public static String getOrderNo() {
        String uuid = UUID.randomUUID().toString().replace("-", "").substring(0, 16).toUpperCase();
        return "DD" + System.currentTimeMillis() + uuid;
    }
}
