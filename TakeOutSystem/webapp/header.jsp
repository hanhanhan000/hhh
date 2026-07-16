<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<nav class="navbar navbar-expand-lg navbar-dark bg-danger shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="index.jsp">🍜 外卖点餐系统</a>
        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav ms-auto">
                <%
                    Object user = session.getAttribute("user");
                    if (user == null) {
                %>
                    <li class="nav-item"><a class="nav-link px-3" href="login.jsp">登录</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="register.jsp">注册</a></li>
                <% } else {
                    com.takeout.entity.User u = (com.takeout.entity.User) user;
                %>
                    <li class="nav-item"><span class="nav-link text-light fw-bold">👋 <%= u.getUsername() %></span></li>
                    <li class="nav-item"><a class="nav-link px-3" href="shop?action=list">首页</a></li>
                    <li class="nav-item"><a class="nav-link px-3 fw-bold text-warning" href="ai?action=recommend">🤖 AI 推荐</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="cart?action=list">🛒 购物车</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="orderStatus?action=myOrders">我的订单</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="address?action=list">地址管理</a></li>
                    <% if (u.getRole() == 1) { %>
                        <li class="nav-item"><a class="nav-link px-3" href="shop?action=myShop">卖家中心</a></li>
                    <% } %>
                    <li class="nav-item"><a class="nav-link px-3" href="logout">退出</a></li>
                <% } %>
            </ul>
        </div>
    </div>
</nav>