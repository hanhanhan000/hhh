<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>店铺列表 - 外卖点餐系统</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <jsp:include page="header.jsp"/>

    <!-- 页面顶部带背景 -->
    <div class="buyer-banner">
        <div class="container">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h3 class="text-white mb-1">🏪 附近店铺</h3>
                    <p class="text-white-50 mb-0">浏览周边美食，发现心仪好店</p>
                </div>
                <a href="ai?action=recommend" class="btn btn-light btn-lg px-4 fw-bold shadow-sm">
                    🤖 AI 智能推荐
                </a>
            </div>
        </div>
    </div>

    <div class="container mt-4">
        <div class="row">
            <c:forEach items="${shopList}" var="shop">
                <div class="col-md-4 mb-4">
                    <div class="card shop-card shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <h5 class="card-title mb-0">${shop.shopName}</h5>
                                <span class="badge bg-success fs-6 px-3">${shop.statusName}</span>
                            </div>
                            <p class="card-text text-muted mb-2">${shop.shopDesc}</p>
                            <p class="small text-muted mb-1">📍 ${shop.address}</p>
                            <p class="small text-muted mb-0">📞 ${shop.phone}</p>
                        </div>
                        <div class="card-footer bg-white border-0 pt-0">
                            <a href="food?action=listByShop&shopId=${shop.id}" class="btn btn-danger w-100 rounded-pill">查看菜单 →</a>
                        </div>
                    </div>
                </div>
            </c:forEach>
            <c:if test="${empty shopList}">
                <div class="col-12 text-center py-5">
                    <div style="font-size:3rem;opacity:0.3;margin-bottom:1rem;">🏪</div>
                    <p class="text-muted">暂无营业中的店铺</p>
                </div>
            </c:if>
        </div>
    </div>
    <jsp:include page="footer.jsp"/>
</body>
</html>