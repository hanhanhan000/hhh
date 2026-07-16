package com.takeout.servlet;

import com.takeout.dao.OrderDao;
import com.takeout.entity.*;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 订单状态管理（支付、接单、配送、完成、取消 + 订单查看）
 */
public class OrderStatusServlet extends HttpServlet {
    private OrderDao orderDao = new OrderDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "myOrders";

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        switch (action) {
            // 买家
            case "myOrders":
                myOrders(req, resp, user);
                break;
            case "detail":
                orderDetail(req, resp, user);
                break;
            case "pay":
                payPage(req, resp, user);
                break;
            case "doPay":
                doPay(req, resp, user);
                break;
            case "cancel":
                cancelOrder(req, resp, user);
                break;
            // 卖家
            case "shopOrders":
                shopOrders(req, resp, user);
                break;
            case "accept":
                acceptOrder(req, resp, user);
                break;
            case "deliver":
                deliverOrder(req, resp, user);
                break;
            case "complete":
                completeOrder(req, resp, user);
                break;
            default:
                myOrders(req, resp, user);
        }
    }

    // 买家：我的订单
    private void myOrders(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        List<Orders> list = orderDao.findByUserId(user.getId());
        req.setAttribute("orderList", list);
        req.getRequestDispatcher("/order.jsp").forward(req, resp);
    }

    // 订单详情
    private void orderDetail(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        Orders order = orderDao.findById(orderId);
        List<OrderItem> items = orderDao.findItemsByOrderId(orderId);
        req.setAttribute("order", order);
        req.setAttribute("orderItems", items);
        req.getRequestDispatcher("/order.jsp").forward(req, resp);
    }

    // 支付页面
    private void payPage(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        Orders order = orderDao.findById(orderId);
        List<OrderItem> items = orderDao.findItemsByOrderId(orderId);
        req.setAttribute("order", order);
        req.setAttribute("orderItems", items);
        req.getRequestDispatcher("/order.jsp").forward(req, resp);
    }

    // 模拟支付
    private void doPay(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        int addressId = Integer.parseInt(req.getParameter("addressId"));
        orderDao.updatePayTime(orderId);
        resp.sendRedirect("orderStatus?action=myOrders");
    }

    // 取消订单
    private void cancelOrder(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        orderDao.updateStatus(orderId, 4);
        resp.sendRedirect("orderStatus?action=myOrders");
    }

    // 卖家：查看店铺订单
    private void shopOrders(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        com.takeout.dao.ShopDao shopDao = new com.takeout.dao.ShopDao();
        Shop shop = shopDao.findBySellerId(user.getId());
        if (shop == null) { resp.sendRedirect("shop?action=myShop"); return; }

        List<Orders> list = orderDao.findByShopId(shop.getId());
        req.setAttribute("orderList", list);
        req.setAttribute("shop", shop);
        req.getRequestDispatcher("/seller/orderManage.jsp").forward(req, resp);
    }

    // 卖家：接单
    private void acceptOrder(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        orderDao.updateStatus(orderId, 1); // 待接单 -> 实际上状态1已经是待接单了，接单操作应该是改为配送中或直接变为待配送
        // 这里接单操作直接设为配送中
        orderDao.updateStatus(orderId, 2);
        resp.sendRedirect("orderStatus?action=shopOrders");
    }

    // 卖家：配送
    private void deliverOrder(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        orderDao.updateStatus(orderId, 2);
        resp.sendRedirect("orderStatus?action=shopOrders");
    }

    // 卖家：完成
    private void completeOrder(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        orderDao.updateStatus(orderId, 3);
        resp.sendRedirect("orderStatus?action=shopOrders");
    }
}
