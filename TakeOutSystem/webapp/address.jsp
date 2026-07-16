<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>地址管理</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
</head>
<body>
    <jsp:include page="header.jsp"/>
    <div class="container mt-4">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <h4>📍收货地址管理</h4>
            <button class="btn btn-danger" data-bs-toggle="modal" data-bs-target="#addModal">+ 新增地址</button>
        </div>

        <c:if test="${empty addressList}">
            <div class="text-center py-5">
                <p class="text-muted">暂无收货地址，请添加</p>
            </div>
        </c:if>

        <div class="row">
            <c:forEach items="${addressList}" var="addr">
                <div class="col-md-6 mb-3">
                    <div class="card ${addr.isDefault == 1 ? 'border-danger' : ''}">
                        <div class="card-body">
                            <div class="d-flex justify-content-between">
                                <div>
                                    <h6>${addr.contactName} &nbsp; ${addr.contactPhone}</h6>
                                    <p class="text-muted mb-1">${addr.detail}</p>
                                    <c:if test="${addr.isDefault == 1}">
                                        <span class="badge bg-danger">默认地址</span>
                                    </c:if>
                                </div>
                                <div>
                                    <c:if test="${addr.isDefault == 0}">
                                        <a href="address?action=setDefault&id=${addr.id}" class="btn btn-sm btn-outline-danger">设为默认</a>
                                    </c:if>
                                    <a href="address?action=delete&id=${addr.id}" class="btn btn-sm btn-outline-danger" onclick="return confirm('确定删除？')">删除</a>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <!-- 新增地址模态框 -->
    <div class="modal fade" id="addModal" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title">新增收货地址</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form action="address?action=add" method="post">
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="form-label">联系人</label>
                            <input type="text" name="contactName" class="form-control" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">联系电话</label>
                            <input type="text" name="contactPhone" class="form-control" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">详细地址</label>
                            <textarea name="detail" class="form-control" rows="2" required></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-danger">保存</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <jsp:include page="footer.jsp"/>
    <script src="static/js/bootstrap.bundle.min.js"></script>
</body>
</html>
