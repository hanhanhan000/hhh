-- ============================================
-- 外卖点餐系统 数据库脚本 takeout.sql
-- ============================================
CREATE DATABASE IF NOT EXISTS takeout DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE takeout;

-- 1. 用户表
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
  `username` VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
  `password` VARCHAR(100) NOT NULL COMMENT '密码',
  `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
  `role` TINYINT NOT NULL DEFAULT 0 COMMENT '角色 0-买家 1-卖家',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. 店铺表
DROP TABLE IF EXISTS `shop`;
CREATE TABLE `shop` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '店铺ID',
  `seller_id` INT NOT NULL COMMENT '卖家用户ID',
  `shop_name` VARCHAR(100) NOT NULL COMMENT '店铺名称',
  `shop_desc` VARCHAR(500) DEFAULT NULL COMMENT '店铺描述',
  `shop_img` VARCHAR(255) DEFAULT NULL COMMENT '店铺图片',
  `phone` VARCHAR(20) DEFAULT NULL COMMENT '联系电话',
  `address` VARCHAR(200) DEFAULT NULL COMMENT '店铺地址',
  `status` TINYINT DEFAULT 1 COMMENT '营业状态 1-营业中 0-已打烊',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  FOREIGN KEY (seller_id) REFERENCES `user`(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. 菜品表
DROP TABLE IF EXISTS `food`;
CREATE TABLE `food` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '菜品ID',
  `shop_id` INT NOT NULL COMMENT '所属店铺ID',
  `food_name` VARCHAR(100) NOT NULL COMMENT '菜品名称',
  `category` VARCHAR(50) DEFAULT NULL COMMENT '菜品分类',
  `price` DECIMAL(10,2) NOT NULL COMMENT '价格',
  `stock` INT DEFAULT 0 COMMENT '库存',
  `food_img` VARCHAR(255) DEFAULT NULL COMMENT '菜品图片',
  `description` VARCHAR(500) DEFAULT NULL COMMENT '菜品描述',
  `status` TINYINT DEFAULT 1 COMMENT '状态 1-上架 0-下架',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  FOREIGN KEY (shop_id) REFERENCES `shop`(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. 收货地址表
DROP TABLE IF EXISTS `address`;
CREATE TABLE `address` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '地址ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `contact_name` VARCHAR(50) NOT NULL COMMENT '联系人',
  `contact_phone` VARCHAR(20) NOT NULL COMMENT '联系电话',
  `detail` VARCHAR(300) NOT NULL COMMENT '详细地址',
  `is_default` TINYINT DEFAULT 0 COMMENT '是否默认 1-默认 0-非默认',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  FOREIGN KEY (user_id) REFERENCES `user`(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. 购物车表
DROP TABLE IF EXISTS `cart`;
CREATE TABLE `cart` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '购物车ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `food_id` INT NOT NULL COMMENT '菜品ID',
  `shop_id` INT NOT NULL COMMENT '店铺ID',
  `quantity` INT DEFAULT 1 COMMENT '数量',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '添加时间',
  FOREIGN KEY (user_id) REFERENCES `user`(id),
  FOREIGN KEY (food_id) REFERENCES `food`(id),
  FOREIGN KEY (shop_id) REFERENCES `shop`(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. 订单主表
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '订单ID',
  `order_no` VARCHAR(50) NOT NULL UNIQUE COMMENT '订单编号',
  `user_id` INT NOT NULL COMMENT '买家ID',
  `shop_id` INT NOT NULL COMMENT '店铺ID',
  `address_id` INT DEFAULT NULL COMMENT '收货地址ID',
  `total_price` DECIMAL(10,2) NOT NULL COMMENT '订单总价',
  `status` TINYINT DEFAULT 0 COMMENT '状态 0-待付款 1-待接单 2-配送中 3-已完成 4-已取消',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `pay_time` DATETIME DEFAULT NULL COMMENT '支付时间',
  FOREIGN KEY (user_id) REFERENCES `user`(id),
  FOREIGN KEY (shop_id) REFERENCES `shop`(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. 订单详情表
DROP TABLE IF EXISTS `order_item`;
CREATE TABLE `order_item` (
  `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '详情ID',
  `order_id` INT NOT NULL COMMENT '订单ID',
  `food_id` INT NOT NULL COMMENT '菜品ID',
  `food_name` VARCHAR(100) NOT NULL COMMENT '菜品名称',
  `price` DECIMAL(10,2) NOT NULL COMMENT '单价',
  `quantity` INT NOT NULL COMMENT '数量',
  `subtotal` DECIMAL(10,2) NOT NULL COMMENT '小计',
  FOREIGN KEY (order_id) REFERENCES `orders`(id),
  FOREIGN KEY (food_id) REFERENCES `food`(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 插入测试数据
INSERT INTO `user` (`username`, `password`, `phone`, `role`) VALUES
('buyer01', '123456', '13800000001', 0),
('seller01', '123456', '13900000001', 1);

INSERT INTO `shop` (`seller_id`, `shop_name`, `shop_desc`, `phone`, `address`, `status`) VALUES
(2, '老王快餐', '经济实惠，出餐快', '13900000001', '北京市朝阳区建国路88号', 1),
(2, '川味小馆', '正宗川菜，麻辣鲜香', '13900000002', '北京市海淀区中关村大街66号', 1);

INSERT INTO `food` (`shop_id`, `food_name`, `category`, `price`, `stock`, `description`, `status`) VALUES
(1, '鱼香肉丝饭', '盖浇饭', 18.00, 100, '经典鱼香肉丝搭配米饭', 1),
(1, '宫保鸡丁饭', '盖浇饭', 20.00, 100, '爽口宫保鸡丁搭配米饭', 1),
(1, '西红柿鸡蛋面', '面食', 15.00, 80, '家常西红柿鸡蛋面', 1),
(2, '麻婆豆腐', '热菜', 22.00, 60, '正宗麻婆豆腐，麻辣可口', 1),
(2, '水煮鱼', '热菜', 48.00, 30, '鲜嫩水煮鱼，麻辣鲜香', 1),
(2, '回锅肉', '热菜', 35.00, 50, '经典回锅肉', 1);
