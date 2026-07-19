package com.takeout.servlet;

import com.takeout.dao.UserDao;
import com.takeout.entity.User;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 管理员系统 - 负责卖家审批管理
 * 管理员不参与点餐流程
 */
public class AdminServlet extends HttpServlet {
    private UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doPost(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        // 验证管理员登录
        HttpSession session = req.getSession();
        User admin = (User) session.getAttribute("user");
        if (admin == null || admin.getRole() != 2) {
            resp.sendRedirect(req.getContextPath() + "/admin/login.jsp");
            return;
        }

        String action = req.getParameter("action");
        if (action == null) action = "dashboard";

        switch (action) {
            case "dashboard":
                dashboard(req, resp);
                break;
            case "pendingSellers":
                pendingSellers(req, resp);
                break;
            case "approve":
                approveSeller(req, resp);
                break;
            case "reject":
                rejectSeller(req, resp);
                break;
            case "allSellers":
                allSellers(req, resp);
                break;
            default:
                dashboard(req, resp);
        }
    }

    /** 管理员首页仪表盘 */
    private void dashboard(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int pendingCount = userDao.countPendingSellers();
        req.setAttribute("pendingCount", pendingCount);
        req.getRequestDispatcher("/admin/index.jsp").forward(req, resp);
    }

    /** 查看待审核卖家列表 */
    private void pendingSellers(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<User> pendingList = userDao.findPendingSellers();
        req.setAttribute("sellerList", pendingList);
        req.getRequestDispatcher("/admin/pendingSellers.jsp").forward(req, resp);
    }

    /** 审批通过卖家 */
    private void approveSeller(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        userDao.updateStatus(id, 1); // 状态设为已通过
        resp.sendRedirect("admin?action=pendingSellers");
    }

    /** 拒绝卖家 */
    private void rejectSeller(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        userDao.updateStatus(id, 2); // 状态设为已拒绝
        resp.sendRedirect("admin?action=pendingSellers");
    }

    /** 查看所有卖家 */
    private void allSellers(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<User> sellerList = userDao.findAllSellers();
        req.setAttribute("sellerList", sellerList);
        req.getRequestDispatcher("/admin/allSellers.jsp").forward(req, resp);
    }
}
