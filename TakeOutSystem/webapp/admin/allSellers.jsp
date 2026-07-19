<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>所有卖家 - 管理员系统</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="../static/css/style.css">
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-dark bg-dark shadow-sm">
        <div class="container">
            <a class="navbar-brand fw-bold" href="../admin?action=dashboard">🔒 管理员系统</a>
            <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#adminNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="adminNav">
                <ul class="navbar-nav ms-auto">
                    <li class="nav-item"><span class="nav-link text-light">👤 ${sessionScope.user.username}</span></li>
                    <li class="nav-item"><a class="nav-link px-3" href="../admin?action=dashboard">仪表盘</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="../admin?action=pendingSellers">待审核卖家</a></li>
                    <li class="nav-item"><a class="nav-link px-3 active fw-bold text-warning" href="../admin?action=allSellers">所有卖家</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="../logout">退出</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <h4>👥 所有卖家列表</h4>
        <p class="text-muted">查看所有卖家账号及其审核状态</p>

        <c:if test="${empty sellerList}">
            <div class="text-center py-5">
                <div style="font-size:4rem;opacity:0.3;margin-bottom:1rem;">📭</div>
                <h5 class="text-muted">暂无卖家</h5>
            </div>
        </c:if>

        <c:if test="${not empty sellerList}">
            <div class="table-responsive">
                <table class="table table-hover align-middle">
                    <thead class="table-dark">
                        <tr>
                            <th>ID</th>
                            <th>用户名</th>
                            <th>手机号</th>
                            <th>注册时间</th>
                            <th>审核状态</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${sellerList}" var="seller">
                            <tr>
                                <td>${seller.id}</td>
                                <td><strong>${seller.username}</strong></td>
                                <td>${seller.phone}</td>
                                <td>${seller.createTime}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${seller.status == 0}">
                                            <span class="badge bg-warning text-dark">待审核</span>
                                        </c:when>
                                        <c:when test="${seller.status == 1}">
                                            <span class="badge bg-success">已通过</span>
                                        </c:when>
                                        <c:when test="${seller.status == 2}">
                                            <span class="badge bg-danger">已拒绝</span>
                                        </c:when>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:if test="${seller.status == 0}">
                                        <a href="../admin?action=approve&id=${seller.id}" class="btn btn-success btn-sm me-1" onclick="return confirm('确认通过卖家【${seller.username}】的入驻申请？')">✅ 通过</a>
                                        <a href="../admin?action=reject&id=${seller.id}" class="btn btn-danger btn-sm" onclick="return confirm('确认拒绝卖家【${seller.username}】的入驻申请？')">❌ 拒绝</a>
                                    </c:if>
                                    <c:if test="${seller.status != 0}">
                                        <span class="text-muted">已处理</span>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </c:if>

        <div class="mt-3">
            <a href="../admin?action=dashboard" class="btn btn-outline-secondary">← 返回仪表盘</a>
        </div>
    </div>
</body>
</html>