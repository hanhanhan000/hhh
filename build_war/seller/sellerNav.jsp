<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<nav class="navbar navbar-expand-lg navbar-dark bg-danger shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="shop?action=myShop">📊 卖家中心</a>
        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#sellerNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="sellerNav">
            <ul class="navbar-nav ms-auto">
                <li class="nav-item">
                    <a class="nav-link px-3 ${param.currentPage == 'shopInfo' ? 'active fw-bold text-warning' : ''}" href="shop?action=myShop">🏪 店铺信息</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link px-3 ${param.currentPage == 'foodManage' ? 'active fw-bold text-warning' : ''}" href="food?action=manage">🍽 菜品管理</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link px-3 ${param.currentPage == 'orderManage' ? 'active fw-bold text-warning' : ''}" href="orderStatus?action=shopOrders">📋 订单管理</a>
                </li>
                <li class="nav-item">
                    <a class="nav-link px-3 ${param.currentPage == 'aiRecommend' ? 'active fw-bold text-warning' : ''}" href="../ai?action=recommend">🤖 AI 助手</a>
                </li>
                <li class="nav-item"><a class="nav-link px-3" href="../shop?action=list">← 返回首页</a></li>
            </ul>
        </div>
    </div>
</nav>
