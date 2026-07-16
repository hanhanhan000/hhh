package com.takeout.servlet;

import com.takeout.dao.CartDao;
import com.takeout.entity.Cart;
import com.takeout.entity.User;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 购物车管理
 */
public class CartServlet extends HttpServlet {
    private CartDao cartDao = new CartDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if (action == null) action = "list";

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");
        if (user == null) { resp.sendRedirect("login.jsp"); return; }

        switch (action) {
            case "add":
                addCart(req, resp, user);
                break;
            case "list":
                listCart(req, resp, user);
                break;
            case "update":
                updateCart(req, resp, user);
                break;
            case "delete":
                deleteCart(req, resp, user);
                break;
            default:
                listCart(req, resp, user);
        }
    }

    private void addCart(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int foodId = Integer.parseInt(req.getParameter("foodId"));
        int shopId = Integer.parseInt(req.getParameter("shopId"));

        Cart existing = cartDao.findByUserAndFood(user.getId(), foodId);
        if (existing != null) {
            cartDao.updateQuantity(existing.getId(), existing.getQuantity() + 1);
        } else {
            Cart cart = new Cart();
            cart.setUserId(user.getId());
            cart.setFoodId(foodId);
            cart.setShopId(shopId);
            cart.setQuantity(1);
            cartDao.insert(cart);
        }
        resp.sendRedirect("cart?action=list");
    }

    private void listCart(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        List<Cart> cartList = cartDao.findByUserId(user.getId());
        double total = cartList.stream().mapToDouble(Cart::getSubtotal).sum();
        req.setAttribute("cartList", cartList);
        req.setAttribute("cartTotal", total);
        req.getRequestDispatcher("/cart.jsp").forward(req, resp);
    }

    private void updateCart(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        int quantity = Integer.parseInt(req.getParameter("quantity"));
        if (quantity <= 0) {
            cartDao.delete(id);
        } else {
            cartDao.updateQuantity(id, quantity);
        }
        resp.sendRedirect("cart?action=list");
    }

    private void deleteCart(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        cartDao.delete(id);
        resp.sendRedirect("cart?action=list");
    }
}
