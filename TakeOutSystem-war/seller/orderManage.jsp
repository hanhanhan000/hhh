<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>订单管理 - 卖家中心</title>
    <link rel="stylesheet" href="../https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="../static/css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    <jsp:include page="sellerNav.jsp">
        <jsp:param name="currentPage" value="orderManage"/>
    </jsp:include>
    <div class="buyer-banner"><div class="container"><div class="d-flex justify-content-between align-items-center"><div><h3 class="text-white mb-1">订单管理</h3><p class="text-white-50 mb-0">${shop.shopName} · 查看和处理顾客订单</p></div>
                <a href="shop?action=myShop" class="btn btn-outline-light btn-sm">← 返回店铺</a>
            </div>
        </div>
    </div>
    <div class="container mt-4">

        <c:if test="${empty orderList}">
            <div class="text-center py-5">
                <div style="font-size:4rem;margin-bottom:1rem;opacity:0.3;">📋</div>
                <h5 class="text-muted">暂无订单</h5>
                <p class="text-muted">当顾客下单后，订单会显示在这里</p>
            </div>
        </c:if>

        <c:forEach items="${orderList}" var="o">
            <div class="card border-0 shadow-sm mb-3">
                <div class="card-header bg-white d-flex justify-content-between align-items-center py-3">
                    <div>
                        <span class="fw-bold">订单号 ${o.orderNo}</span>
                        <span class="text-muted ms-3" style="font-size:0.85rem;">${o.createTime}</span>
                    </div>
                    <span class="badge fs-6 px-3 py-2
                        <c:choose>
                            <c:when test="${o.status == 0}">bg-warning text-dark</c:when>
                            <c:when test="${o.status == 1}">bg-info</c:when>
                            <c:when test="${o.status == 2}">bg-primary</c:when>
                            <c:when test="${o.status == 3}">bg-success</c:when>
                            <c:when test="${o.status == 4}">bg-secondary</c:when>
                        </c:choose>
                    ">${o.statusName}</span>
                </div>
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <p class="mb-1"><strong>订单金额：</strong><span class="text-danger h5">￥<fmt:formatNumber value="${o.totalPrice}" pattern="0.00"/></span></p>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="orderStatus?action=detail&orderId=${o.id}" class="btn btn-outline-danger btn-sm">查看详情</a>
                            <c:if test="${o.status == 1}">
                                <a href="orderStatus?action=accept&orderId=${o.id}" class="btn btn-success btn-sm" onclick="return confirm('确认接单？')">✅ 接单</a>
                            </c:if>
                            <c:if test="${o.status == 2}">
                                <a href="orderStatus?action=complete&orderId=${o.id}" class="btn btn-success btn-sm" onclick="return confirm('确认已完成配送？')">🚚 完成配送</a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
    <jsp:include page="../footer.jsp"/>
</body>
</html>
