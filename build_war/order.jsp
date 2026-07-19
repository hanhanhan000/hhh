<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>我的订单</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <jsp:include page="header.jsp"/>
    <div class="container mt-4">
        <h4 class="mb-4">📋 我的订单</h4>

        <c:choose>
            <%-- 订单详情视图 --%>
            <c:when test="${not empty order}">
                <div class="card mb-4">
                    <div class="card-header d-flex justify-content-between">
                        <span>订单编号: ${order.orderNo}</span>
                        <span class="badge
                            <c:choose>
                                <c:when test="${order.status == 0}">bg-warning text-dark</c:when>
                                <c:when test="${order.status == 1}">bg-info</c:when>
                                <c:when test="${order.status == 2}">bg-primary</c:when>
                                <c:when test="${order.status == 3}">bg-success</c:when>
                                <c:when test="${order.status == 4}">bg-secondary</c:when>
                            </c:choose>
                        ">${order.statusName}</span>
                    </div>
                    <div class="card-body">
                        <p><strong>店铺：</strong>${order.shopName}</p>
                        <p><strong>收货信息：</strong>${order.contactName} ${order.contactPhone}</p>
                        <p><strong>收货地址：</strong>${order.addressDetail}</p>
                        <p><strong>下单时间：</strong>${order.createTime}</p>
                        <c:if test="${order.payTime != null}">
                            <p><strong>支付时间：</strong>${order.payTime}</p>
                        </c:if>
                        <hr>
                        <h6>订单菜品</h6>
                        <table class="table table-sm">
                            <thead><tr><th>菜品</th><th>单价</th><th>数量</th><th>小计</th></tr></thead>
                            <tbody>
                                <c:forEach items="${orderItems}" var="item">
                                    <tr>
                                        <td>${item.foodName}</td>
                                        <td>￥${item.price}</td>
                                        <td>${item.quantity}</td>
                                        <td>￥<fmt:formatNumber value="${item.subtotal}" pattern="0.00"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                        <h5 class="text-danger text-end">总计: ￥<fmt:formatNumber value="${order.totalPrice}" pattern="0.00"/></h5>
                    </div>
                    <div class="card-footer">
                        <c:if test="${order.status == 0}">
                            <form action="orderStatus?action=doPay" method="post" class="d-inline">
                                <input type="hidden" name="orderId" value="${order.id}">
                                <input type="hidden" name="addressId" value="${order.addressId}">
                                <button type="submit" class="btn btn-danger">💳 模拟支付</button>
                            </form>
                            <a href="orderStatus?action=cancel&orderId=${order.id}" class="btn btn-outline-secondary" onclick="return confirm('确定取消订单？')">取消订单</a>
                        </c:if>
                        <a href="orderStatus?action=myOrders" class="btn btn-outline-danger">返回订单列表</a>
                    </div>
                </div>
            </c:when>

            <%-- 订单列表视图 --%>
            <c:otherwise>
                <c:if test="${empty orderList}">
                    <div class="text-center py-5">
                        <p class="text-muted">暂无订单</p>
                        <a href="shop?action=list" class="btn btn-danger">去下单</a>
                    </div>
                </c:if>
                <c:forEach items="${orderList}" var="o">
                    <div class="card mb-3">
                        <div class="card-body d-flex justify-content-between align-items-center">
                            <div>
                                <h6>${o.shopName}</h6>
                                <p class="mb-1">订单号: ${o.orderNo}</p>
                                <span class="text-danger fw-bold">￥<fmt:formatNumber value="${o.totalPrice}" pattern="0.00"/></span>
                            </div>
                            <div class="text-end">
                                <span class="badge
                                    <c:choose>
                                        <c:when test="${o.status == 0}">bg-warning text-dark</c:when>
                                        <c:when test="${o.status == 1}">bg-info</c:when>
                                        <c:when test="${o.status == 2}">bg-primary</c:when>
                                        <c:when test="${o.status == 3}">bg-success</c:when>
                                        <c:when test="${o.status == 4}">bg-secondary</c:when>
                                    </c:choose>
                                ">${o.statusName}</span>
                                <br>
                                <a href="orderStatus?action=detail&orderId=${o.id}" class="btn btn-sm btn-outline-danger mt-2">查看详情</a>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
    <jsp:include page="footer.jsp"/>
</body>
</html>
