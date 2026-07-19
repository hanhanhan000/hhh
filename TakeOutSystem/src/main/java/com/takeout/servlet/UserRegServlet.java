package com.takeout.servlet;

import com.takeout.dao.UserDao;
import com.takeout.entity.User;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 用户注册
 */
public class UserRegServlet extends HttpServlet {
    private UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String phone = req.getParameter("phone");
        int role = Integer.parseInt(req.getParameter("role"));

        // 检查用户名是否已存在
        if (userDao.findByUsername(username) != null) {
            req.setAttribute("msg", "用户名已存在！");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
            return;
        }

        User user = new User();
        user.setUsername(username);
        user.setPassword(password);
        user.setPhone(phone);
        user.setRole(role);

        // 卖家注册需管理员审批，状态设为待审核(0)；买家直接通过(1)
        if (role == 1) {
            user.setStatus(0); // 待审核
        } else {
            user.setStatus(1); // 已通过
        }

        int result = userDao.insert(user);
        if (result > 0) {
            if (role == 1) {
                // 卖家注册成功，提示等待审核
                resp.sendRedirect("login.jsp?reg=seller_pending");
            } else {
                resp.sendRedirect("login.jsp?reg=ok");
            }
        } else {
            req.setAttribute("msg", "注册失败，请重试！");
            req.getRequestDispatcher("/register.jsp").forward(req, resp);
        }
    }
}
