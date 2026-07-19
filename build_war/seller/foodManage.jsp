<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>菜品管理 - 卖家中心</title>
    <link rel="stylesheet" href="../https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="../static/css/style.css">
    <style>
        .ai-gen-btn {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 6px;
            padding: 0.25rem 0.8rem;
            font-size: 0.82rem;
            cursor: pointer;
            transition: all 0.2s;
        }
        .ai-gen-btn:hover { opacity: 0.85; color: white; }
        .ai-gen-area {
            background: #f8f9ff;
            border: 1px dashed #667eea;
            border-radius: 8px;
            padding: 1rem;
            margin-top: 0.5rem;
            display: none;
        }
        .ai-gen-area.show { display: block; }
        .ai-gen-result {
            background: white;
            border-radius: 6px;
            padding: 0.8rem;
            margin-top: 0.5rem;
            font-size: 0.9rem;
            white-space: pre-wrap;
            max-height: 200px;
            overflow-y: auto;
        }
        .ai-fill-btn {
            background: #e74c3c;
            color: white;
            border: none;
            border-radius: 4px;
            padding: 0.2rem 0.6rem;
            font-size: 0.8rem;
            cursor: pointer;
            margin-left: 0.3rem;
        }
        .ai-fill-btn:hover { background: #c0392b; }
        .ai-loading-sm {
            display: inline-block;
            width: 14px; height: 14px;
            border: 2px solid #eee;
            border-top-color: #667eea;
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
            vertical-align: middle;
            margin-right: 4px;
        }
        @keyframes spin { to { transform: rotate(360deg); } }
    </style>
</head>
<body>
    <jsp:include page="../header.jsp"/>
    <jsp:include page="sellerNav.jsp">
        <jsp:param name="currentPage" value="foodManage"/>
    </jsp:include>
    <div class="buyer-banner"><div class="container"><div class="d-flex justify-content-between align-items-center"><div><h3 class="text-white mb-1">菜品管理</h3><p class="text-white-50 mb-0">${shop.shopName} · 管理你的菜品</p></div>
                <button class="btn btn-light btn-lg px-4" data-bs-toggle="modal" data-bs-target="#addModal">✨ 新增菜品</button>
            </div>
        </div>
    </div>
    <div class="container mt-4">

        <c:if test="${empty foodList}">
            <div class="text-center py-5">
                <div style="font-size:4rem;margin-bottom:1rem;opacity:0.3;">🍽</div>
                <h5 class="text-muted">暂无菜品，请添加</h5>
            </div>
        </c:if>

        <div class="table-responsive">
        <table class="table table-hover align-middle">
            <thead class="table-danger">
                <tr>
                    <th>菜品名称</th>
                    <th>分类</th>
                    <th>价格</th>
                    <th>库存</th>
                    <th>描述</th>
                    <th>状态</th>
                    <th>操作</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach items="${foodList}" var="food">
                    <tr>
                        <td class="fw-bold">${food.foodName}</td>
                        <td>${food.category}</td>
                        <td class="text-danger fw-bold">￥${food.price}</td>
                        <td>${food.stock}</td>
                        <td class="text-muted small" style="max-width:150px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">${food.description}</td>
                        <td>
                            <c:if test="${food.status == 1}"><span class="badge bg-success">上架</span></c:if>
                            <c:if test="${food.status == 0}"><span class="badge bg-secondary">下架</span></c:if>
                        </td>
                        <td>
                            <div class="d-flex gap-1">
                                <a href="food?action=toggleStatus&id=${food.id}" class="btn btn-sm ${food.status == 1 ? 'btn-outline-warning' : 'btn-outline-success'}">
                                    ${food.status == 1 ? '下架' : '上架'}
                                </a>
                                <a href="food?action=edit&id=${food.id}" class="btn btn-sm btn-outline-primary">编辑</a>
                                <a href="food?action=delete&id=${food.id}" class="btn btn-sm btn-outline-danger" onclick="return confirm('确定删除该菜品？')">删除</a>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
        </div>
    </div>

    <!-- 新增菜品模态框 -->
    <div class="modal fade" id="addModal" tabindex="-1">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header"><h5 class="mb-0">新增菜品</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <form action="food?action=add" method="post">
                    <div class="modal-body">
                        <div class="alert alert-info d-flex align-items-center py-2" style="font-size:0.9rem;">
                            <span style="font-size:1.2rem;margin-right:0.5rem;">🤖</span>
                            <div><strong>AI 智能文案</strong> — 输入菜名和主料，AI 自动生成描述
                            <button type="button" class="ai-gen-btn ms-2" onclick="toggleAIGen('add')">✨ 去生成</button></div>
                        </div>
                        <div class="ai-gen-area" id="aiGenArea_add">
                            <div class="row">
                                <div class="col-md-6 mb-2">
                                    <label style="font-size:0.85rem;">菜品名称</label>
                                    <input type="text" id="aiFoodName_add" class="form-control form-control-sm" placeholder="如：鱼香肉丝饭">
                                </div>
                                <div class="col-md-6 mb-2">
                                    <label style="font-size:0.85rem;">主要食材</label>
                                    <input type="text" id="aiIngredients_add" class="form-control form-control-sm" placeholder="如：猪肉、木耳、胡萝卜">
                                </div>
                            </div>
                            <button type="button" class="ai-gen-btn mt-1" onclick="generateDescription('add')">🚀 AI 生成文案</button>
                            <div class="ai-gen-result" id="aiResult_add"></div>
                        </div>

                        <div class="mb-3"><label class="form-label">菜品名称 <span class="text-danger">*</span></label><input type="text" name="foodName" id="foodName_add" class="form-control" required></div>
                        <div class="mb-3"><label class="form-label">分类</label><input type="text" name="category" id="category_add" class="form-control" placeholder="如：盖浇饭、面食、热菜"></div>
                        <div class="row mb-3">
                            <div class="col-md-6"><label class="form-label">价格 <span class="text-danger">*</span></label><input type="number" step="0.01" name="price" class="form-control" required></div>
                            <div class="col-md-6"><label class="form-label">库存</label><input type="number" name="stock" class="form-control" value="100"></div>
                        </div>
                        <div class="mb-3"><label class="form-label">菜品描述</label><textarea name="description" id="desc_add" class="form-control" rows="3"></textarea></div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-danger">添加</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- 编辑菜品模态框 -->
    <c:if test="${not empty food}">
    <div class="modal fade" id="editModal" tabindex="-1">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header"><h5 class="mb-0">编辑菜品</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <form action="food?action=update" method="post">
                    <input type="hidden" name="id" value="${food.id}">
                    <div class="modal-body">
                        <div class="alert alert-info d-flex align-items-center py-2" style="font-size:0.9rem;">
                            <span style="font-size:1.2rem;margin-right:0.5rem;">🤖</span>
                            <div><strong>AI 智能文案</strong> — 输入菜名和主料，AI 自动生成描述
                            <button type="button" class="ai-gen-btn ms-2" onclick="toggleAIGen('edit')">✨ 去生成</button></div>
                        </div>
                        <div class="ai-gen-area" id="aiGenArea_edit">
                            <div class="row">
                                <div class="col-md-6 mb-2">
                                    <label style="font-size:0.85rem;">菜品名称</label>
                                    <input type="text" id="aiFoodName_edit" class="form-control form-control-sm" placeholder="如：鱼香肉丝饭">
                                </div>
                                <div class="col-md-6 mb-2">
                                    <label style="font-size:0.85rem;">主要食材</label>
                                    <input type="text" id="aiIngredients_edit" class="form-control form-control-sm" placeholder="如：猪肉、木耳、胡萝卜">
                                </div>
                            </div>
                            <button type="button" class="ai-gen-btn mt-1" onclick="generateDescription('edit')">🚀 AI 生成文案</button>
                            <div class="ai-gen-result" id="aiResult_edit"></div>
                        </div>

                        <div class="mb-3"><label class="form-label">菜品名称 <span class="text-danger">*</span></label><input type="text" name="foodName" id="foodName_edit" value="${food.foodName}" class="form-control" required></div>
                        <div class="mb-3"><label class="form-label">分类</label><input type="text" name="category" id="category_edit" value="${food.category}" class="form-control"></div>
                        <div class="row mb-3">
                            <div class="col-md-6"><label class="form-label">价格 <span class="text-danger">*</span></label><input type="number" step="0.01" name="price" value="${food.price}" class="form-control" required></div>
                            <div class="col-md-6"><label class="form-label">库存</label><input type="number" name="stock" value="${food.stock}" class="form-control"></div>
                        </div>
                        <div class="mb-3"><label class="form-label">菜品描述</label><textarea name="description" id="desc_edit" class="form-control" rows="3">${food.description}</textarea></div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-danger">保存</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <script>window.onload = function() { var m = new bootstrap.Modal(document.getElementById("editModal")); m.show(); };</script>
    </c:if>

    <script>
        function toggleAIGen(mode) {
            document.getElementById("aiGenArea_" + mode).classList.toggle("show");
        }
        function generateDescription(mode) {
            var foodName = document.getElementById("aiFoodName_" + mode).value.trim();
            var ingredients = document.getElementById("aiIngredients_" + mode).value.trim();
            if (!foodName) { alert("请输入菜品名称"); return; }
            var resultDiv = document.getElementById("aiResult_" + mode);
            resultDiv.innerHTML = '<span class="ai-loading-sm"></span> AI 正在创作中...';
            var xhr = new XMLHttpRequest();
            xhr.open("POST", "../ai?action=generateDescription", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        if (data.success) {
                            var reply = data.reply;
                            var fillBtn = '<button class="ai-fill-btn" onclick="fillToForm(\'' + mode + '\',\'' + reply.replace(/'/g, "\\'").replace(/"/g, "&quot;").replace(/\n/g, "\\n") + '\')">📋 回填到表单</button>';
                            resultDiv.innerHTML = reply.replace(/\n/g, "<br>") + "<br>" + fillBtn;
                        } else { resultDiv.innerHTML = "生成失败，请重试"; }
                    } catch(e) { resultDiv.innerHTML = "解析失败"; }
                }
            };
            xhr.send("foodName=" + encodeURIComponent(foodName) + "&ingredients=" + encodeURIComponent(ingredients || "新鲜食材"));
        }
        function fillToForm(mode, text) {
            var descField = document.getElementById("desc_" + mode);
            var lines = text.split("\\n");
            var descParts = [];
            for (var i = 0; i < lines.length; i++) {
                var line = lines[i].trim();
                if (line && !line.startsWith("【") && line.indexOf(":") < 0) descParts.push(line);
            }
            descField.value = descParts.length > 0 ? descParts[0] : text.replace(/【.*?】/g, "").replace(/\n/g, " ").trim();
            var categoryField = document.getElementById("category_" + mode);
            var catMatch = text.match(/【口味标签】(.+)/);
            if (catMatch && categoryField && !categoryField.value) categoryField.value = catMatch[1].trim();
            alert("✅ 已回填到表单，请根据需要调整后提交！");
        }
    </script>
    <jsp:include page="../footer.jsp"/>
</body>
</html>
