<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>管理员登录</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="../static/css/style.css">
</head>
<body class="bg-light">
    <div class="container">
        <div class="row justify-content-center mt-5">
            <div class="col-md-5">
                <div class="card shadow">
                    <div class="card-header bg-dark text-white text-center">
                        <h4>🔒 管理员登录</h4>
                    </div>
                    <div class="card-body p-4">
                        <% if (request.getAttribute("msg") != null) { %>
                            <div class="alert alert-danger"><%= request.getAttribute("msg") %></div>
                        <% } %>
                        <form action="../login" method="post">
                            <div class="mb-3">
                                <label class="form-label">管理员账号</label>
                                <input type="text" name="username" class="form-control" required>
                            </div>
                            <div class="mb-3">
                                <label class="form-label">密码</label>
                                <input type="password" name="password" class="form-control" required>
                            </div>
                            <button type="submit" class="btn btn-dark w-100">登录管理后台</button>
                        </form>
                        <p class="text-center mt-3"><a href="../login.jsp">← 返回用户登录</a></p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
