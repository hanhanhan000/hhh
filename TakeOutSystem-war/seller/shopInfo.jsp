<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>卖家中心 - 店铺管理</title>
    <link rel="stylesheet" href="../https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="../static/css/style.css">
</head>
<body>
    <jsp:include page="../header.jsp"/>
    <jsp:include page="sellerNav.jsp">
        <jsp:param name="currentPage" value="shopInfo"/>
    </jsp:include>
    <div class="buyer-banner"><div class="container"><div class="d-flex justify-content-between align-items-center"><div><h3 class="text-white mb-1">卖家中心</h3><p class="text-white-50 mb-0">管理你的店铺和订单</p></div>
                <c:if test="${not empty shop}">
                    <span class="badge fs-6 px-3 py-2 ${shop.status == 1 ? 'bg-success' : 'bg-secondary'}">
                        ${shop.status == 1 ? '营业中' : '已打烊'}
                    </span>
                </c:if>
            </div>
        </div>
    </div>

    <div class="container mt-4">

        <c:if test="${empty shop}">
            <div class="text-center py-5">
                <div style="font-size:4rem;opacity:0.3;margin-bottom:1rem;">🏪</div>
                <h5 class="text-muted">您还没有开店</h5>
                <p class="text-muted">成为卖家，发布美食，开始接单！</p>
                <button class="btn btn-danger btn-lg px-4 mt-2" data-bs-toggle="modal" data-bs-target="#createModal">✨ 立即创建店铺</button>
            </div>

            <div class="modal fade" id="createModal" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <div class="modal-header"><h5 class="mb-0">创建店铺</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                        <form action="shop?action=create" method="post">
                            <div class="modal-body">
                                <div class="mb-3"><label class="form-label">店铺名称 <span class="text-danger">*</span></label><input type="text" name="shopName" class="form-control" required></div>
                                <div class="mb-3"><label class="form-label">店铺描述</label><textarea name="shopDesc" class="form-control" rows="2"></textarea></div>
                                <div class="row mb-3">
                                    <div class="col-md-6"><label class="form-label">联系电话</label><input type="text" name="phone" class="form-control"></div>
                                    <div class="col-md-6"><label class="form-label">店铺地址</label><input type="text" name="address" class="form-control"></div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                                <button type="submit" class="btn btn-danger">创建店铺</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </c:if>

        <c:if test="${not empty shop}">
            <!-- 店铺信息卡片 -->
            <div class="card border-0 shadow-sm mb-3">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start">
                        <div>
                            <h5 class="mb-2">${shop.shopName}</h5>
                            <p class="text-muted mb-2">${shop.shopDesc}</p>
                            <p class="mb-1 small">📞 ${shop.phone} &nbsp; 📍 ${shop.address}</p>
                        </div>
                        <div class="text-end">
                            <button class="btn btn-outline-danger btn-sm" data-bs-toggle="modal" data-bs-target="#editModal">编辑</button>
                            <a href="shop?action=toggleStatus&id=${shop.id}" class="btn btn-sm ${shop.status == 1 ? 'btn-outline-warning' : 'btn-outline-success'}">
                                ${shop.status == 1 ? '打烊' : '营业'}
                            </a>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 编辑模态框 -->
            <div class="modal fade" id="editModal" tabindex="-1">
                <div class="modal-dialog modal-dialog-centered">
                    <div class="modal-content">
                        <div class="modal-header"><h5 class="mb-0">编辑店铺信息</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                        <form action="shop?action=update" method="post">
                            <input type="hidden" name="id" value="${shop.id}">
                            <div class="modal-body">
                                <div class="mb-3"><label class="form-label">店铺名称 <span class="text-danger">*</span></label><input type="text" name="shopName" value="${shop.shopName}" class="form-control" required></div>
                                <div class="mb-3"><label class="form-label">店铺描述</label><textarea name="shopDesc" class="form-control" rows="2">${shop.shopDesc}</textarea></div>
                                <div class="row mb-3">
                                    <div class="col-md-6"><label class="form-label">联系电话</label><input type="text" name="phone" value="${shop.phone}" class="form-control"></div>
                                    <div class="col-md-6"><label class="form-label">店铺地址</label><input type="text" name="address" value="${shop.address}" class="form-control"></div>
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
        </c:if>
    </div>
    <jsp:include page="../footer.jsp"/>
</body>
</html>

