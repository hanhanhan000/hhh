<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>用户登录</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body class="bg-light">
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-5">
                <div class="card shadow">
                    <div class="card-header bg-danger text-white text-center">
                        <h4>🔑 用户登录</h4>
                    </div>
                    <div class="card-body p-4">
                        <% if (request.getParameter("reg") != null) {
                            String reg = request.getParameter("reg");
                            if ("seller_pending".equals(reg)) { %>
                                <div class="alert alert-warning">注册成功！您的卖家账号已提交审核，请等待管理员审批通过后再登录。</div>
                            <% } else { %>
                                <div class="alert alert-success">注册成功！请登录。</div>
                            <% }
                        } %>
                        <% if (request.getAttribute("msg") != null) { %>
                            <div class="alert alert-danger"><%= request.getAttribute("msg") %></div>
                        <% } %>
                        <form action="login" method="post">
                            <div class="mb-3">
                                <label class="form-label">用户名</label>
                                <input type="text" name="username" class="form-control" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">密码</label>
                                <input type="password" name="password" class="form-control" required>
                            </div>
                            <button type="submit" class="btn btn-danger w-100">登录</button>
                        </form>
                        <p class="text-center mt-3">还没有账号？<a href="register.jsp">立即注册</a></p>
                        <p class="text-center mt-2 mb-0"><a href="admin/login.jsp" class="text-muted small">🔒 管理员登录</a></p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
