package com.takeout.servlet;

import com.takeout.dao.ShopDao;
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
 * 店铺管理（买家浏览 + 卖家管理）
 */
public class ShopServlet extends HttpServlet {
    private ShopDao shopDao = new ShopDao();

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
            case "list":
                listShops(req, resp);
                break;
            case "detail":
                shopDetail(req, resp);
                break;
            case "myShop":
                myShop(req, resp);
                break;
            case "create":
                createShop(req, resp);
                break;
            case "edit":
                editShop(req, resp);
                break;
            case "update":
                updateShop(req, resp);
                break;
            case "toggleStatus":
                toggleStatus(req, resp);
                break;
            default:
                listShops(req, resp);
        }
    }

    // 买家：店铺列表
    private void listShops(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Shop> list = shopDao.findAllOpen();
        req.setAttribute("shopList", list);
        req.getRequestDispatcher("/shopList.jsp").forward(req, resp);
    }

    // 买家：店铺详情
    private void shopDetail(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Shop shop = shopDao.findById(id);
        req.setAttribute("shop", shop);
        req.getRequestDispatcher("/foodList.jsp").forward(req, resp);
    }

    // 卖家：查看自己的店铺
    private void myShop(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }
        Shop shop = shopDao.findBySellerId(user.getId());
        req.setAttribute("shop", shop);
        req.getRequestDispatcher("/seller/shopInfo.jsp").forward(req, resp);
    }

    // 卖家：创建店铺
    private void createShop(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        String shopName = req.getParameter("shopName");
        String shopDesc = req.getParameter("shopDesc");
        String phone = req.getParameter("phone");
        String address = req.getParameter("address");

        Shop shop = new Shop();
        shop.setSellerId(user.getId());
        shop.setShopName(shopName);
        shop.setShopDesc(shopDesc);
        shop.setPhone(phone);
        shop.setAddress(address);
        shop.setStatus(1);

        shopDao.insert(shop);
        resp.sendRedirect("shop?action=myShop");
    }

    // 卖家：跳转编辑页面
    private void editShop(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }
        Shop shop = shopDao.findBySellerId(user.getId());
        req.setAttribute("shop", shop);
        req.getRequestDispatcher("/seller/shopInfo.jsp").forward(req, resp);
    }

    // 卖家：更新店铺
    private void updateShop(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        int id = Integer.parseInt(req.getParameter("id"));
        Shop shop = shopDao.findById(id);
        if (shop.getSellerId() != user.getId()) { resp.sendError(403); return; }

        shop.setShopName(req.getParameter("shopName"));
        shop.setShopDesc(req.getParameter("shopDesc"));
        shop.setPhone(req.getParameter("phone"));
        shop.setAddress(req.getParameter("address"));
        shopDao.update(shop);
        resp.sendRedirect("shop?action=myShop");
    }

    // 卖家：切换营业状态
    private void toggleStatus(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        int id = Integer.parseInt(req.getParameter("id"));
        Shop shop = shopDao.findById(id);
        if (shop.getSellerId() != user.getId()) { resp.sendError(403); return; }

        int newStatus = shop.getStatus() == 1 ? 0 : 1;
        shopDao.updateStatus(id, newStatus);
        resp.sendRedirect("shop?action=myShop");
    }
}
