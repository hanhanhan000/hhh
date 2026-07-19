<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>用户注册</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body class="bg-light">
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-5">
                <div class="card shadow">
                    <div class="card-header bg-danger text-white text-center">
                        <h4>📑 用户注册</h4>
                    </div>
                    <div class="card-body p-4">
                        <% if (request.getAttribute("msg") != null) { %>
                            <div class="alert alert-danger"><%= request.getAttribute("msg") %></div>
                        <% } %>
                        <form action="register" method="post">
                            <div class="mb-3">
                                <label class="form-label">用户名</label>
                                <input type="text" name="username" class="form-control" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">密码</label>
                                <input type="password" name="password" class="form-control" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">手机号</label>
                                <input type="text" name="phone" class="form-control">
                            </div>
                            <div class="mb-3">
                                <label class="form-label">注册身份</label>
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" name="role" value="0" checked>
                                    <label class="form-check-label">买家（点餐）</label>
                                </div>
                                <div class="form-check">
                                    <input class="form-check-input" type="radio" name="role" value="1">
                                    <label class="form-check-label">卖家（开店）</label>
                                </div>
                                <div class="alert alert-warning mt-2 mb-0 py-2 small">
                                    ⚠️ 注册为卖家需要管理员审批通过后才能登录
                                </div>
                            </div>
                            <button type="submit" class="btn btn-danger w-100">注册</button>
                        </form>
                        <p class="text-center mt-3">已有账号？<a href="login.jsp">立即登录</a></p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
