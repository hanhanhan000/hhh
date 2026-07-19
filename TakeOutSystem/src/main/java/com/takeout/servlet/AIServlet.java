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
import java.util.*;
import java.util.stream.Collectors;

public class AIServlet extends HttpServlet {
    private OrderDao orderDao = new OrderDao();
    private FoodDao foodDao = new FoodDao();
    private ShopDao shopDao = new ShopDao();
    private CartDao cartDao = new CartDao();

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
            case "smartSearch":
                smartSearch(req, resp);
                break;
            case "orderInsights":
                orderInsights(req, resp);
                break;
            case "generateDescription":
                generateDescription(req, resp);
                break;
            default:
                recommendPage(req, resp);
        }
    }

    // ===== 推荐页面 =====
    private void recommendPage(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        List<Shop> shops = shopDao.findAllOpen();
        req.setAttribute("shopList", shops);
        if (user != null) {
            List<Orders> orders = orderDao.findByUserId(user.getId());
            List<String> historyDishes = orders.stream()
                .flatMap(o -> orderDao.findItemsByOrderId(o.getId()).stream())
                .map(OrderItem::getFoodName).distinct().collect(Collectors.toList());
            req.setAttribute("historyDishes", historyDishes);
        }
        req.getRequestDispatcher("/aiRecommend.jsp").forward(req, resp);
    }

    // ===== AI 智能推荐 =====
    private void askAI(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        String preference = req.getParameter("preference");
        String historyStr = req.getParameter("history");

        List<Shop> shops = shopDao.findAllOpen();
        List<FoodWithShop> allFoods = new ArrayList<>();
        for (Shop shop : shops) {
            List<Food> foods = foodDao.findOnShelfByShopId(shop.getId());
            for (Food f : foods) {
                allFoods.add(new FoodWithShop(f, shop.getShopName()));
            }
        }

        if (AIUtil.isMockMode()) {
            String reply = localRecommend(allFoods, preference, historyStr);
            String foodsJson = buildFoodsJson(allFoods, reply);
            out.print("{\"success\":true,\"reply\":" + jsonEscape(reply) + ",\"foods\":" + foodsJson + "}");
            return;
        }

        StringBuilder menuInfo = new StringBuilder("【系统今日菜品】\n");
        for (FoodWithShop fws : allFoods) {
            menuInfo.append("- ").append(fws.food.getFoodName())
                    .append(" | \uffe5").append(fws.food.getPrice())
                    .append(" | 店铺:").append(fws.shopName)
                    .append(" | 分类:").append(fws.food.getCategory() != null ? fws.food.getCategory() : "无")
                    .append("\n");
        }

        StringBuilder userInfo = new StringBuilder();
        userInfo.append("【用户偏好】").append(preference != null && !preference.isEmpty() ? preference : "无特殊要求");
        if (historyStr != null && !historyStr.isEmpty()) {
            userInfo.append("\n【历史常点】").append(historyStr);
        }

        String prompt = "你是一个外卖点餐系统的智能推荐助手。"
                + "请根据以下菜品信息和用户偏好，推荐3-5道最适合用户的菜品。"
                + "要求：1) 说明推荐理由 2) 标注每道菜品的店铺名 3) 如果用户有忌口请避开\n"
                + userInfo.toString() + "\n\n" + menuInfo.toString()
                + "\n请按格式回复：\n"
                + "【推荐清单】\n1. 菜品名 - 店铺名 - 价格 - 推荐理由\n...\n【推荐总结】一句话总结";

        String aiResponse = AIUtil.chat(prompt);
        if (aiResponse.isEmpty()) {
            aiResponse = localRecommend(allFoods, preference, historyStr);
        }

        String foodsJson = buildFoodsJson(allFoods, aiResponse);
        out.print("{\"success\":true,\"reply\":" + jsonEscape(aiResponse) + ",\"foods\":" + foodsJson + "}");
    }

    // ===== 本地推荐 =====
    private String localRecommend(List<FoodWithShop> allFoods, String preference, String historyStr) {
        if (allFoods.isEmpty()) {
            return "当前暂无营业中的店铺和上架菜品，请稍后再来查看～";
        }
        List<FoodWithShop> candidates = new ArrayList<>(allFoods);
        String pref = (preference != null) ? preference.toLowerCase() : "";
        if (!pref.isEmpty() && !pref.contains("无")) {
            if (pref.contains("不辣") || pref.contains("清淡")) {
                candidates.removeIf(f -> f.food.getFoodName().toLowerCase().contains("辣")
                    || f.food.getFoodName().toLowerCase().contains("椒")
                    || f.food.getFoodName().toLowerCase().contains("麻辣"));
            }
            if (pref.contains("素") || pref.contains("vegetarian")) {
                candidates.removeIf(f -> {
                    String n = f.food.getFoodName().toLowerCase();
                    return n.contains("肉") || n.contains("鸡") || n.contains("鱼")
                        || n.contains("排骨") || n.contains("牛") || n.contains("羊");
                });
            }
        }
        candidates.sort(Comparator.comparingDouble(f -> f.food.getPrice()));
        int limit = Math.min(5, candidates.size());
        StringBuilder sb = new StringBuilder("【推荐清单】\n");
        for (int i = 0; i < limit; i++) {
            FoodWithShop fws = candidates.get(i);
            sb.append(i + 1).append(". ").append(fws.food.getFoodName())
              .append(" - ").append(fws.shopName)
              .append(" - \uffe5").append(fws.food.getPrice());
            if (pref.contains("不辣") || pref.contains("清淡")) {
                sb.append(" - 口味清淡，适合不喜辣的朋友");
            } else if (fws.food.getCategory() != null) {
                sb.append(" - ").append(fws.food.getCategory()).append("风味");
            } else {
                sb.append(" - 物美价廉，值得品尝");
            }
            sb.append("\n");
        }
        if (allFoods.size() > limit) {
            sb.append("\n\ud83d\udca1 还有 ").append(allFoods.size() - limit).append(" 道菜品等你探索！\n");
        }
        sb.append("\n【推荐总结】为您精选了 ").append(limit).append(" 道人气菜品");
        if (!pref.isEmpty() && !pref.contains("无")) {
            sb.append("，已按您的口味偏好筛选");
        }
        sb.append("，祝您用餐愉快！");
        return sb.toString();
    }

    // ===== AI 智能搜索 =====
    private void smartSearch(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        String keyword = req.getParameter("keyword");
        if (keyword == null || keyword.trim().isEmpty()) {
            out.print("{\"success\":false,\"message\":\"请输入搜索关键词\"}");
            return;
        }
        keyword = keyword.trim().toLowerCase();

        List<Shop> shops = shopDao.findAllOpen();
        List<Map<String, Object>> results = new ArrayList<>();

        for (Shop shop : shops) {
            List<Food> foods = foodDao.findOnShelfByShopId(shop.getId());
            for (Food f : foods) {
                int score = matchScore(f, shop, keyword);
                if (score > 0) {
                    Map<String, Object> item = new LinkedHashMap<>();
                    item.put("id", f.getId());
                    item.put("name", f.getFoodName());
                    item.put("price", f.getPrice());
                    item.put("shopId", f.getShopId());
                    item.put("shopName", shop.getShopName());
                    item.put("category", f.getCategory());
                    item.put("score", score);
                    item.put("reason", getMatchReason(f, shop, keyword));
                    results.add(item);
                }
            }
        }

        results.sort((a, b) -> Integer.compare((int) b.get("score"), (int) a.get("score")));
        int limit = Math.min(20, results.size());
        results = results.subList(0, limit);

        StringBuilder json = new StringBuilder("{\"success\":true,\"total\":").append(results.size())
            .append(",\"keyword\":").append(jsonEscape(keyword))
            .append(",\"results\":[");
        for (int i = 0; i < results.size(); i++) {
            Map<String, Object> item = results.get(i);
            if (i > 0) json.append(",");
            json.append("{")
                .append("\"id\":").append(item.get("id")).append(",")
                .append("\"name\":").append(jsonEscape((String) item.get("name"))).append(",")
                .append("\"price\":").append(item.get("price")).append(",")
                .append("\"shopId\":").append(item.get("shopId")).append(",")
                .append("\"shopName\":").append(jsonEscape((String) item.get("shopName"))).append(",")
                .append("\"category\":").append(jsonEscape((String) item.get("category"))).append(",")
                .append("\"reason\":").append(jsonEscape((String) item.get("reason")))
                .append("}");
        }
        json.append("]}");
        out.print(json.toString());
    }

    private int matchScore(Food food, Shop shop, String keyword) {
        int score = 0;
        String name = food.getFoodName().toLowerCase();
        String category = food.getCategory() != null ? food.getCategory().toLowerCase() : "";
        String shopName = shop.getShopName().toLowerCase();
        String desc = food.getDescription() != null ? food.getDescription().toLowerCase() : "";
        if (name.equals(keyword)) score += 100;
        else if (name.contains(keyword)) score += 50;
        else if (keyword.contains(name)) score += 30;
        if (category.contains(keyword) || keyword.contains(category)) score += 20;
        if (shopName.contains(keyword)) score += 15;
        if (desc.contains(keyword)) score += 10;
        if (keyword.length() >= 2) {
            for (int i = 0; i < keyword.length() - 1; i++) {
                String sub = keyword.substring(i, i + 2);
                if (name.contains(sub)) score += 5;
                if (category.contains(sub)) score += 3;
            }
        }
        return score;
    }

    private String getMatchReason(Food food, Shop shop, String keyword) {
        String name = food.getFoodName().toLowerCase();
        String category = food.getCategory() != null ? food.getCategory().toLowerCase() : "";
        if (name.contains(keyword) || name.equals(keyword)) {
            return "菜品名包含\u300c" + keyword + "\u300d";
        }
        if (category.contains(keyword)) {
            return "分类\u300c" + food.getCategory() + "\u300d匹配";
        }
        return "相关推荐";
    }

    // ===== AI 菜品文案生成 =====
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

        String reply;
        if (AIUtil.isMockMode()) {
            reply = AIUtil.generateDescription(foodName, ingredients, category);
        } else {
            String prompt = "你是一个菜品营销文案专家。请为以下菜品生成营销文案。\n"
                + "菜品名：" + foodName + "\n"
                + (ingredients != null && !ingredients.isEmpty() ? "食材：" + ingredients + "\n" : "")
                + (category != null && !category.isEmpty() ? "分类：" + category + "\n" : "")
                + "请按以下格式回复：\n"
                + "【菜品简介】...\n【口味标签】...\n【推荐话术】...\n【食材说明】...";
            reply = AIUtil.chat(prompt);
            if (reply.isEmpty()) {
                reply = AIUtil.generateDescription(foodName, ingredients, category);
            }
        }
        out.print("{\"success\":true,\"reply\":" + jsonEscape(reply) + "}");
    }

    // ===== AI 订单分析 =====
    private void orderInsights(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        PrintWriter out = resp.getWriter();

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            out.print("{\"success\":false,\"message\":\"请先登录\"}");
            return;
        }

        List<Orders> orders = orderDao.findByUserId(user.getId());
        if (orders.isEmpty()) {
            out.print("{\"success\":true,\"totalOrders\":0,\"totalSpent\":0,\"favShop\":\"暂无\",\"favFood\":\"暂无\",\"insight\":\"您还没有下过单，快去下单吧！\"}");
            return;
        }

        double totalSpent = 0;
        int completedOrders = 0;
        Map<String, Integer> shopCount = new HashMap<>();
        Map<String, Integer> foodCount = new HashMap<>();

        for (Orders o : orders) {
            if (o.getStatus() == 3) completedOrders++;
            totalSpent += o.getTotalPrice();
            shopCount.merge(o.getShopName(), 1, Integer::sum);
            List<OrderItem> items = orderDao.findItemsByOrderId(o.getId());
            for (OrderItem item : items) {
                foodCount.merge(item.getFoodName(), item.getQuantity(), Integer::sum);
            }
        }

        String favShop = shopCount.entrySet().stream()
            .max(Map.Entry.comparingByValue())
            .map(Map.Entry::getKey).orElse("暂无");

        String favFood = foodCount.entrySet().stream()
            .max(Map.Entry.comparingByValue())
            .map(Map.Entry::getKey).orElse("暂无");

        StringBuilder insight = new StringBuilder();
        insight.append("\ud83d\udcca 您共下了 ").append(orders.size()).append(" 个订单，已完成 ").append(completedOrders)
               .append(" 个，累计消费 \uffe5").append(String.format("%.2f", totalSpent)).append("。");
        if (completedOrders > 0) {
            insight.append(" 最爱店铺：\u300c").append(favShop).append("\u300d，最爱菜品：\u300c").append(favFood).append("\u300d。");
            double avg = totalSpent / orders.size();
            insight.append(" 平均每单 \uffe5").append(String.format("%.2f", avg)).append("。");
        }

        StringBuilder json = new StringBuilder();
        json.append("{\"success\":true,\"totalOrders\":").append(orders.size())
            .append(",\"completedOrders\":").append(completedOrders)
            .append(",\"totalSpent\":").append(totalSpent)
            .append(",\"favShop\":").append(jsonEscape(favShop))
            .append(",\"favFood\":").append(jsonEscape(favFood))
            .append(",\"insight\":").append(jsonEscape(insight.toString()))
            .append("}");
        out.print(json.toString());
    }

    // ===== 辅助方法 =====

    private String buildFoodsJson(List<FoodWithShop> allFoods, String reply) {
        StringBuilder json = new StringBuilder("[");
        boolean first = true;
        for (FoodWithShop fws : allFoods) {
            if (reply.contains(fws.food.getFoodName())) {
                if (!first) json.append(",");
                json.append("{\"id\":").append(fws.food.getId())
                    .append(",\"shopId\":").append(fws.food.getShopId())
                    .append(",\"name\":").append(jsonEscape(fws.food.getFoodName()))
                    .append(",\"price\":").append(fws.food.getPrice())
                    .append("}");
                first = false;
            }
        }
        json.append("]");
        return json.toString();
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

    private static class FoodWithShop {
        Food food;
        String shopName;
        FoodWithShop(Food f, String shopName) {
            this.food = f;
            this.shopName = shopName;
        }
    }
}