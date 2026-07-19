<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>管理员后台</title>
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
                    <li class="nav-item"><a class="nav-link px-3" href="../admin?action=allSellers">所有卖家</a></li>
                    <li class="nav-item"><a class="nav-link px-3" href="../logout">退出</a></li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container mt-5">
        <div class="row mb-4">
            <div class="col">
                <h3>📊 管理仪表盘</h3>
                <p class="text-muted">欢迎回来，管理员 ${sessionScope.user.username}</p>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6 mb-4">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-body text-center py-5">
                        <div style="font-size:4rem;margin-bottom:1rem;">⏳</div>
                        <h5 class="fw-bold">待审核卖家</h5>
                        <p class="display-4 fw-bold text-warning">${pendingCount}</p>
                        <a href="../admin?action=pendingSellers" class="btn btn-dark">查看详情 →</a>
                    </div>
                </div>
            </div>
            <div class="col-md-6 mb-4">
                <div class="card border-0 shadow-sm h-100">
                    <div class="card-body text-center py-5">
                        <div style="font-size:4rem;margin-bottom:1rem;">👥</div>
                        <h5 class="fw-bold">卖家管理</h5>
                        <p class="text-muted">查看所有卖家账号及审核状态</p>
                        <a href="../admin?action=allSellers" class="btn btn-dark">查看所有卖家 →</a>
                    </div>
                </div>
            </div>
        </div>

        <div class="alert alert-info mt-3">
            <strong>提示：</strong>管理员系统仅用于卖家注册审批管理，不参与点餐流程。
        </div>
    </div>
</body>
</html>
