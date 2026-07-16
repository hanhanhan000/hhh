<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>${shop.shopName} - 菜品列表</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <jsp:include page="header.jsp"/>
    <div class="buyer-banner">
        <div class="container">
            <div class="d-flex align-items-center justify-content-between">
                <div>
                    <h3 class="text-white mb-1">${shop.shopName}</h3>
                    <p class="text-white-50 mb-0">📍 ${shop.address} &nbsp; 📞 ${shop.phone}</p>
                </div>
                <a href="shop?action=list" class="btn btn-outline-light btn-sm">← 返回店铺列表</a>
            </div>
        </div>
    </div>
    <div class="container mt-4">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb mb-0">
                    <li class="breadcrumb-item"><a href="shop?action=list">店铺列表</a></li>
                    <li class="breadcrumb-item active">${shop.shopName}</li>
                </ol>
            </nav>
        </div>

        <div class="card mb-4 border-0 shadow-sm">
            <div class="card-body">
                <h4>${shop.shopName}</h4>
                <p class="text-muted mb-0">${shop.shopDesc}</p>
            </div>
        </div>

        <h5 class="mb-3">🍽 全部菜品</h5>
        <div class="row">
            <c:forEach items="${foodList}" var="food">
                <div class="col-md-4 mb-4">
                    <div class="card shadow-sm h-100">
                        <div class="card-body">
                            <h5 class="card-title">${food.foodName}</h5>
                            <p class="text-muted small">${food.category}</p>
                            <p class="text-danger h5">￥${food.price}</p>
                            <p class="small text-muted">库存: ${food.stock}</p>
                            <c:if test="${not empty food.description}">
                                <p class="small text-muted">${food.description}</p>
                            </c:if>
                            <c:if test="${food.stock <= 0}">
                                <span class="badge bg-secondary">已售罄</span>
                            </c:if>
                        </div>
                        <div class="card-footer bg-white">
                            <c:if test="${food.stock > 0}">
                                <a href="cart?action=add&foodId=${food.id}&shopId=${shop.id}" class="btn btn-danger btn-sm w-100">加入购物车</a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </c:forEach>
            <c:if test="${empty foodList}">
                <div class="col-12 text-center py-5">
                    <p class="text-muted">该店铺暂无上架菜品</p>
                </div>
            </c:if>
        </div>
    </div>
    <jsp:include page="footer.jsp"/>
</body>
</html>