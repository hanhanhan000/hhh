<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>购物车 - 外卖点餐系统</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <jsp:include page="header.jsp"/>
    <div class="container mt-4">
        <h4 class="mb-4">🛒 我的购物车</h4>

        <c:if test="${empty cartList}">
            <div class="text-center py-5">
                <p class="text-muted">购物车是空的，赶紧去选购美食吧！</p>
                <a href="shop?action=list" class="btn btn-danger">浏览店铺</a>
            </div>
        </c:if>

        <c:if test="${not empty cartList}">
            <form action="orderCreate" method="post">
                <div class="row">
                    <div class="col-md-8">
                        <c:forEach items="${cartList}" var="item">
                            <div class="card mb-3">
                                <div class="card-body d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="mb-1">${item.foodName}</h6>
                                        <span class="text-danger">￥${item.price}</span>
                                        <span class="text-muted ms-2">小计: ￥<fmt:formatNumber value="${item.subtotal}" pattern="0.00"/></span>
                                    </div>
                                    <div class="d-flex align-items-center">
                                        <a href="cart?action=update&id=${item.id}&quantity=${item.quantity - 1}" class="btn btn-outline-secondary btn-sm">-</a>
                                        <span class="mx-2 fw-bold">${item.quantity}</span>
                                        <a href="cart?action=update&id=${item.id}&quantity=${item.quantity + 1}" class="btn btn-outline-secondary btn-sm">+</a>
                                        <a href="cart?action=delete&id=${item.id}" class="btn btn-outline-danger btn-sm ms-2" onclick="return confirm('确定删除？')">🗑</a>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="col-md-4">
                        <div class="card">
                            <div class="card-header bg-danger text-white">
                                <h6 class="mb-0">订单摘要</h6>
                            </div>
                            <div class="card-body">
                                <h5 class="text-danger">总计: ￥<fmt:formatNumber value="${cartTotal}" pattern="0.00"/></h5>
                                <hr>
                                <div class="mb-3">
                                    <label class="form-label">选择收货地址</label>
                                    <jsp:include page="addressSelect.jsp"/>
                                </div>
                                <button type="submit" class="btn btn-danger w-100">提交订单</button>
                            </div>
                        </div>
                    </div>
                </div>
            </form>
        </c:if>
    </div>
    <jsp:include page="footer.jsp"/>
</body>
</html>