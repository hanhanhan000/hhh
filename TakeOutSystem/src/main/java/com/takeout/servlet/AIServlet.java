package com.takeout.servlet;

import com.takeout.dao.*;
import com.takeout.entity.*;
import com.takeout.util.AIUtil;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.stream.Collectors;

/**
 * AI 智能功能 Servlet
 * 功能1: 买家智能点餐推荐
 * 功能2: 卖家菜品文案自动生成
 */
public class AIServlet extends HttpServlet {
    private OrderDao orderDao = new OrderDao();
    private FoodDao foodDao = new FoodDao();
    private ShopDao shopDao = new ShopDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "";

        switch (action) {
            case "recommend":
                recommendPage(req, resp);
                break;
            case "ask":
                askAI(req, resp);
                break;
            case "generateDescription":
                generateDescription(req, resp);
                break;
            default:
                recommendPage(req, resp);
        }
    }

    // ========== 功能1: AI 智能推荐页面 ==========
    private void recommendPage(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // 获取所有营业中的店铺
        List<Shop> shops = shopDao.findAllOpen();
        req.setAttribute("shopList", shops);

        // 如果用户已登录，获取历史订单中的菜品作为"常点菜品"
        if (user != null) {
            List<Orders> orders = orderDao.findByUserId(user.getId());
            // 从历史订单提取菜品名称（去重）
            List<String> historyDishes = orders.stream()
                .flatMap(o -> orderDao.findItemsByOrderId(o.getId()).stream())
                .map(OrderItem::getFoodName)
                .distinct()
                .collect(Collectors.toList());
            req.setAttribute("historyDishes", historyDishes);
        }

        req.getRequestDispatcher("/aiRecommend.jsp").forward(req, resp);
    }

    // ========== 功能1: 调用 AI 进行推荐 ==========
    private void askAI(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        String preference = req.getParameter("preference"); // 用户偏好/忌口
        String historyStr = req.getParameter("history");    // 历史订单菜品

        // 从数据库获取所有上架菜品
        List<Food> allFoods = new java.util.ArrayList<>();
        List<Shop> shops = shopDao.findAllOpen();
        for (Shop shop : shops) {
            List<Food> foods = foodDao.findOnShelfByShopId(shop.getId());
            for (Food f : foods) {
                f.setDescription(shop.getShopName()); // 暂存店铺名用于推荐
                allFoods.add(f);
            }
        }

        // 构建菜单信息
        StringBuilder menuInfo = new StringBuilder();
        menuInfo.append("【系统今日菜品】\n");
        for (Food f : allFoods) {
            menuInfo.append("- ").append(f.getFoodName())
                    .append(" | ￥").append(f.getPrice())
                    .append(" | 店铺:").append(f.getDescription())
                    .append(" | 分类:").append(f.getCategory() != null ? f.getCategory() : "无")
                    .append("\n");
        }

        // 构建用户信息
        StringBuilder userInfo = new StringBuilder();
        userInfo.append("【用户偏好】").append(preference != null && !preference.isEmpty() ? preference : "无特殊要求");
        if (historyStr != null && !historyStr.isEmpty()) {
            userInfo.append("\n【历史常点】").append(historyStr);
        }

        // 调用 AI
        String prompt = "你是一个外卖点餐系统的智能推荐助手。" +
                "请根据以下菜品信息和用户偏好，推荐3-5道最适合用户的菜品。" +
                "要求：1) 说明推荐理由 2) 标注每道菜品的店铺名 3) 如果用户有忌口请避开\n" +
                userInfo.toString() + "\n\n" + menuInfo.toString() +
                "\n请按格式回复：\n" +
                "【推荐清单】\n1. 菜品名 - 店铺名 - 价格 - 推荐理由\n...\n【推荐总结】一句话总结";

        String aiResponse = AIUtil.chat(prompt);

        // 同时返回菜品ID列表（用于前端一键加购）
        StringBuilder idJson = new StringBuilder("[");
        boolean first = true;
        // 简单解析 AI 回复中的菜品名，匹配数据库中的 ID
        for (Food f : allFoods) {
            if (aiResponse.contains(f.getFoodName())) {
                if (!first) idJson.append(",");
                idJson.append("{\"id\":").append(f.getId())
                      .append(",\"shopId\":").append(f.getShopId())
                      .append(",\"name\":\"").append(f.getFoodName()).append("\"}");
                first = false;
            }
        }
        idJson.append("]");

        out.print("{\"success\":true,\"reply\":" + jsonEscape(aiResponse) + ",\"foods\":" + idJson.toString() + "}");
    }

    // ========== 功能2: AI 菜品文案生成 ==========
    private void generateDescription(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        String foodName = req.getParameter("foodName");
        String ingredients = req.getParameter("ingredients");
        String category = req.getParameter("category");

        if (foodName == null || foodName.trim().isEmpty()) {
            out.print("{\"success\":false,\"message\":\"请输入菜品名称\"}");
            return;
        }

        String prompt = "生成简介|" + foodName + "|" + (ingredients != null ? ingredients : "新鲜食材");
        String aiResponse = AIUtil.chat(prompt);

        out.print("{\"success\":true,\"reply\":" + jsonEscape(aiResponse) + "}");
    }

    private String jsonEscape(String s) {
        if (s == null) return "\"\"";
        StringBuilder sb = new StringBuilder();
        sb.append('"');
        for (char c : s.toCharArray()) {
            switch (c) {
                case '"': sb.append("\\\""); break;
                case '\\': sb.append("\\\\"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default: sb.append(c);
            }
        }
        sb.append('"');
        return sb.toString();
    }
}