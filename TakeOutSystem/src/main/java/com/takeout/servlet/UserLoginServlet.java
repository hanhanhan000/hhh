package com.takeout.servlet;

import com.takeout.dao.UserDao;
import com.takeout.entity.User;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 用户登录 & 退出
 */
public class UserLoginServlet extends HttpServlet {
    private UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // 退出登录
        HttpSession session = req.getSession();
        session.invalidate();
        resp.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String username = req.getParameter("username");
        String password = req.getParameter("password");

        User user = userDao.findByUsername(username);
        if (user == null || !user.getPassword().equals(password)) {
            req.setAttribute("msg", "用户名或密码错误！");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
            return;
        }

        // 管理员从后台登录入口登录，这里不做拦截
        if (user.getRole() == 2) {
            HttpSession session = req.getSession();
            session.setAttribute("user", user);
            resp.sendRedirect("admin/index.jsp");
            return;
        }

        // 卖家账号检查审核状态
        if (user.getRole() == 1) {
            if (user.getStatus() == 0) {
                req.setAttribute("msg", "您的卖家账号正在审核中，请等待管理员审批通过后再登录！");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            } else if (user.getStatus() == 2) {
                req.setAttribute("msg", "您的卖家账号审核未通过，如有疑问请联系管理员！");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
        }

        HttpSession session = req.getSession();
        session.setAttribute("user", user);

        // 根据角色跳转
        if (user.getRole() == 1) {
            // 卖家跳转到店铺管理
            resp.sendRedirect("shop?action=myShop");
        } else {
            resp.sendRedirect("shop?action=list");
        }
    }
}
