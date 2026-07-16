package com.takeout.servlet;

import com.takeout.dao.AddressDao;
import com.takeout.entity.Address;
import com.takeout.entity.User;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 收货地址管理
 */
public class AddressServlet extends HttpServlet {
    private AddressDao addressDao = new AddressDao();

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
            case "list":
                listAddress(req, resp, user);
                break;
            case "add":
                addAddress(req, resp, user);
                break;
            case "update":
                updateAddress(req, resp, user);
                break;
            case "delete":
                deleteAddress(req, resp, user);
                break;
            case "setDefault":
                setDefault(req, resp, user);
                break;
            default:
                listAddress(req, resp, user);
        }
    }

    private void listAddress(HttpServletRequest req, HttpServletResponse resp, User user) throws ServletException, IOException {
        List<Address> list = addressDao.findByUserId(user.getId());
        req.setAttribute("addressList", list);
        req.getRequestDispatcher("/address.jsp").forward(req, resp);
    }

    private void addAddress(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        String contactName = req.getParameter("contactName");
        String contactPhone = req.getParameter("contactPhone");
        String detail = req.getParameter("detail");

        Address address = new Address();
        address.setUserId(user.getId());
        address.setContactName(contactName);
        address.setContactPhone(contactPhone);
        address.setDetail(detail);

        // 如果没有地址，设为默认
        List<Address> existing = addressDao.findByUserId(user.getId());
        address.setIsDefault(existing.isEmpty() ? 1 : 0);

        addressDao.insert(address);
        resp.sendRedirect("address?action=list");
    }

    private void updateAddress(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        Address address = addressDao.findById(id);
        if (address.getUserId() != user.getId()) { resp.sendError(403); return; }

        address.setContactName(req.getParameter("contactName"));
        address.setContactPhone(req.getParameter("contactPhone"));
        address.setDetail(req.getParameter("detail"));
        addressDao.update(address);
        resp.sendRedirect("address?action=list");
    }

    private void deleteAddress(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        addressDao.delete(id);
        resp.sendRedirect("address?action=list");
    }

    private void setDefault(HttpServletRequest req, HttpServletResponse resp, User user) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        addressDao.clearDefault(user.getId());
        Address address = addressDao.findById(id);
        address.setIsDefault(1);
        addressDao.update(address);
        resp.sendRedirect("address?action=list");
    }
}
