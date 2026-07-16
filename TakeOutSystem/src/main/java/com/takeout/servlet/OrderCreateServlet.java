package com.takeout.servlet;

import com.takeout.dao.*;
import com.takeout.entity.*;
import com.takeout.util.UUIDUtil;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 创建订单
 */
public class OrderCreateServlet extends HttpServlet {
    private CartDao cartDao = new CartDao();
    private AddressDao addressDao = new AddressDao();
    private OrderDao orderDao = new OrderDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        List<Cart> cartList = cartDao.findByUserId(user.getId());
        if (cartList.isEmpty()) {
            resp.sendRedirect("cart?action=list");
            return;
        }

        // 获取收货地址
        int addressId = Integer.parseInt(req.getParameter("addressId"));
        Address address = addressDao.findById(addressId);
        if (address == null) { resp.sendRedirect("address?action=list"); return; }

        // 计算总价，获取店铺ID
        double total = 0;
        int shopId = cartList.get(0).getShopId();
        for (Cart c : cartList) {
            total += c.getSubtotal();
        }

        // 创建订单
        String orderNo = UUIDUtil.getOrderNo();
        Orders order = new Orders();
        order.setOrderNo(orderNo);
        order.setUserId(user.getId());
        order.setShopId(shopId);
        order.setAddressId(addressId);
        order.setTotalPrice(total);
        order.setStatus(0); // 待付款

        int orderId = orderDao.insert(order); // 现在直接返回ID

        // 添加订单详情
        for (Cart c : cartList) {
            OrderItem item = new OrderItem();
            item.setOrderId(orderId);
            item.setFoodId(c.getFoodId());
            item.setFoodName(c.getFoodName());
            item.setPrice(c.getPrice());
            item.setQuantity(c.getQuantity());
            item.setSubtotal(c.getSubtotal());
            orderDao.insertItem(item);
        }

        // 清空购物车
        cartDao.clearByUser(user.getId());

        // 跳转到模拟支付页面
        resp.sendRedirect("orderStatus?action=pay&orderId=" + orderId);
    }
}
