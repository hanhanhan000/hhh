<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>外卖点餐系统</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <jsp:include page="header.jsp"/>
    <%
        Object user = session.getAttribute("user");
    %>

    <!-- Hero 区域 -->
    <div class="buyer-banner">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-md-7">
                    <h1 class="text-white fw-bold display-5 mb-3">🍜 外卖点餐系统</h1>
                    <p class="text-white-50 lead mb-4">在线浏览周边美食，一键下单，快速配送</p>
                    <% if (user == null) { %>
                        <a href="login.jsp" class="btn btn-light btn-lg px-4 me-2 fw-bold shadow-sm">立即登录</a>
                        <a href="register.jsp" class="btn btn-outline-light btn-lg px-4">注册账号</a>
                    <% } else { %>
                        <a href="shop?action=list" class="btn btn-light btn-lg px-4 fw-bold shadow-sm">浏览店铺</a>
                        <a href="ai?action=recommend" class="btn btn-outline-light btn-lg px-4 ms-2">🤖 AI 推荐</a>
                    <% } %>
                </div>
                <div class="col-md-5 text-center d-none d-md-block">
                    <div style="font-size:8rem;opacity:0.8;line-height:1;">🍜</div>
                </div>
            </div>
        </div>
    </div>

    <!-- 功能介绍 -->
    <div class="container mt-5">
        <div class="row text-center">
            <div class="col-md-4 mb-4">
                <div class="card h-100 border-0 shadow-sm py-4">
                    <div class="card-body">
                        <div style="font-size:3rem;margin-bottom:1rem;">🍔</div>
                        <h5 class="card-title fw-bold">浏览美食</h5>
                        <p class="card-text text-muted">浏览周边店铺，发现心仪美食</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4 mb-4">
                <div class="card h-100 border-0 shadow-sm py-4">
                    <div class="card-body">
                        <div style="font-size:3rem;margin-bottom:1rem;">🛵</div>
                        <h5 class="card-title fw-bold">在线下单</h5>
                        <p class="card-text text-muted">加入购物车，快速下单支付</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4 mb-4">
                <div class="card h-100 border-0 shadow-sm py-4">
                    <div class="card-body">
                        <div style="font-size:3rem;margin-bottom:1rem;">📦</div>
                        <h5 class="card-title fw-bold">快速配送</h5>
                        <p class="card-text text-muted">实时查看订单状态</p>
                    </div>
                </div>
            </div>
        </div>

        <div class="text-center mt-4 mb-5">
            <p class="text-muted">本系统支持买家和卖家双角色，买家可以浏览店铺、选购菜品、下单支付；卖家可以开店、上架菜品、管理订单。</p>
        </div>
    </div>

    <jsp:include page="footer.jsp"/>
</body>
</html>