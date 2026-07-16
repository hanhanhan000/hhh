package com.takeout.servlet;

import com.takeout.dao.FoodDao;
import com.takeout.entity.Food;
import com.takeout.entity.Shop;
import com.takeout.entity.User;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 菜品管理（卖家端管理 + 买家端查看）
 */
public class FoodServlet extends HttpServlet {
    private FoodDao foodDao = new FoodDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "listByShop":
                listByShop(req, resp);
                break;
            case "manage":
                manage(req, resp);
                break;
            case "add":
                addFood(req, resp);
                break;
            case "edit":
                editFood(req, resp);
                break;
            case "update":
                updateFood(req, resp);
                break;
            case "delete":
                deleteFood(req, resp);
                break;
            case "toggleStatus":
                toggleStatus(req, resp);
                break;
            default:
                resp.sendRedirect("shop?action=list");
        }
    }

    // 买家：按店铺查看菜品
    private void listByShop(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int shopId = Integer.parseInt(req.getParameter("shopId"));
        com.takeout.dao.ShopDao shopDao = new com.takeout.dao.ShopDao();
        Shop shop = shopDao.findById(shopId);
        List<Food> foodList = foodDao.findOnShelfByShopId(shopId);
        req.setAttribute("shop", shop);
        req.setAttribute("foodList", foodList);
        req.getRequestDispatcher("/foodList.jsp").forward(req, resp);
    }

    // 卖家：管理自家菜品
    private void manage(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        com.takeout.dao.ShopDao shopDao = new com.takeout.dao.ShopDao();
        Shop shop = shopDao.findBySellerId(user.getId());
        if (shop == null) {
            resp.sendRedirect("shop?action=myShop");
            return;
        }

        List<Food> foodList = foodDao.findByShopId(shop.getId());
        req.setAttribute("shop", shop);
        req.setAttribute("foodList", foodList);
        req.getRequestDispatcher("/seller/foodManage.jsp").forward(req, resp);
    }

    // 卖家：新增菜品
    private void addFood(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        com.takeout.dao.ShopDao shopDao = new com.takeout.dao.ShopDao();
        Shop shop = shopDao.findBySellerId(user.getId());
        if (shop == null) { resp.sendRedirect("shop?action=myShop"); return; }

        Food food = new Food();
        food.setShopId(shop.getId());
        food.setFoodName(req.getParameter("foodName"));
        food.setCategory(req.getParameter("category"));
        food.setPrice(Double.parseDouble(req.getParameter("price")));
        food.setStock(Integer.parseInt(req.getParameter("stock")));
        food.setDescription(req.getParameter("description"));
        food.setStatus(1);

        foodDao.insert(food);
        resp.sendRedirect("food?action=manage");
    }

    // 卖家：跳转修改页面
    private void editFood(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Food food = foodDao.findById(id);
        req.setAttribute("food", food);
        req.getRequestDispatcher("/seller/foodManage.jsp").forward(req, resp);
    }

    // 卖家：更新菜品
    private void updateFood(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Food food = foodDao.findById(id);
        food.setFoodName(req.getParameter("foodName"));
        food.setCategory(req.getParameter("category"));
        food.setPrice(Double.parseDouble(req.getParameter("price")));
        food.setStock(Integer.parseInt(req.getParameter("stock")));
        food.setDescription(req.getParameter("description"));
        foodDao.update(food);
        resp.sendRedirect("food?action=manage");
    }

    // 卖家：删除菜品
    private void deleteFood(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        foodDao.delete(id);
        resp.sendRedirect("food?action=manage");
    }

    // 卖家：切换上架/下架
    private void toggleStatus(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Food food = foodDao.findById(id);
        int newStatus = food.getStatus() == 1 ? 0 : 1;
        foodDao.updateStatus(id, newStatus);
        resp.sendRedirect("food?action=manage");
    }
}
