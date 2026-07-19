<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>AI 智能助手 - 外卖点餐系统</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
    <style>
        .ai-hero {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 16px;
            padding: 2rem;
            margin-bottom: 1.5rem;
        }
        .ai-hero h2 { font-size: 1.6rem; font-weight: 700; }
        .ai-hero p { opacity: 0.9; margin-bottom: 0; font-size: 0.95rem; }

        .ai-tabs .nav-link {
            color: #666;
            border: none;
            padding: 0.7rem 1.2rem;
            font-weight: 600;
            font-size: 0.95rem;
            border-radius: 10px 10px 0 0;
        }
        .ai-tabs .nav-link.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
        }
        .ai-tabs .nav-link:hover:not(.active) { background: #f0f0ff; }

        .ai-chat-box {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.08);
            overflow: hidden;
        }
        .ai-messages {
            height: 380px;
            overflow-y: auto;
            padding: 1.5rem;
            background: #f8f9ff;
        }
        .ai-msg { margin-bottom: 1rem; display: flex; }
        .ai-msg.bot { justify-content: flex-start; }
        .ai-msg.user { justify-content: flex-end; }
        .ai-msg .bubble {
            max-width: 80%;
            padding: 0.8rem 1rem;
            border-radius: 12px;
            font-size: 0.92rem;
            line-height: 1.6;
            white-space: pre-wrap;
        }
        .ai-msg.bot .bubble {
            background: white;
            border: 1px solid #e8e8e8;
            border-bottom-left-radius: 4px;
            color: #333;
        }
        .ai-msg.user .bubble {
            background: #667eea;
            color: white;
            border-bottom-right-radius: 4px;
        }
        .ai-msg .bubble .food-tag {
            display: inline-block;
            background: #fff3cd;
            color: #856404;
            padding: 2px 8px;
            border-radius: 4px;
            font-size: 0.85rem;
            margin: 2px;
            cursor: pointer;
            border: 1px solid #ffc107;
        }
        .ai-msg .bubble .food-tag:hover { background: #ffe69c; }
        .ai-input-bar {
            display: flex;
            padding: 0.8rem 1rem;
            border-top: 1px solid #eee;
            background: white;
        }
        .ai-input-bar input {
            flex: 1;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            padding: 0.5rem 1rem;
            font-size: 0.92rem;
            outline: none;
        }
        .ai-input-bar input:focus { border-color: #667eea; }
        .ai-input-bar button {
            margin-left: 0.5rem;
            padding: 0.5rem 1.2rem;
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
        }
        .ai-input-bar button:hover { opacity: 0.9; }
        .ai-quick-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 0.4rem;
            padding: 0.6rem 1rem;
            background: white;
            border-top: 1px solid #f0f0f0;
        }
        .ai-quick-tags .tag {
            padding: 0.25rem 0.7rem;
            border-radius: 20px;
            font-size: 0.8rem;
            cursor: pointer;
            border: 1px solid #d0d0d0;
            color: #666;
            background: #fafafa;
            transition: all 0.2s;
        }
        .ai-quick-tags .tag:hover {
            background: #667eea;
            color: white;
            border-color: #667eea;
        }
        .ai-loading {
            display: none;
            text-align: center;
            padding: 1rem;
            color: #999;
        }
        .ai-loading .spinner {
            display: inline-block;
            width: 18px; height: 18px;
            border: 3px solid #eee;
            border-top-color: #667eea;
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
            vertical-align: middle;
            margin-right: 6px;
        }
        @keyframes spin { to { transform: rotate(360deg); } }
        .batch-cart-btn {
            background: linear-gradient(135deg, #e74c3c, #c0392b);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 0.5rem 1rem;
            font-weight: 600;
            cursor: pointer;
            font-size: 0.9rem;
        }
        .batch-cart-btn:hover { opacity: 0.9; }

        /* Search results */
        .search-results { max-height: 420px; overflow-y: auto; }
        .search-item {
            background: white;
            border: 1px solid #eee;
            border-radius: 10px;
            padding: 0.8rem 1rem;
            margin-bottom: 0.6rem;
            transition: all 0.2s;
        }
        .search-item:hover { border-color: #667eea; box-shadow: 0 2px 8px rgba(102,126,234,0.1); }

        /* Insights */
        .insight-card {
            background: linear-gradient(135deg, #fff5f5, #fff0f6);
            border-radius: 12px;
            padding: 1.5rem;
            border: 1px solid #ffd6d6;
            margin-bottom: 1rem;
        }
        .insight-stat {
            text-align: center;
            padding: 1rem;
            background: white;
            border-radius: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        .insight-stat .num {
            font-size: 1.8rem;
            font-weight: 700;
            color: #e74c3c;
        }
        .insight-stat .label { font-size: 0.85rem; color: #999; margin-top: 0.2rem; }
    </style>
</head>
<body>
    <jsp:include page="header.jsp"/>
    <div class="container mt-4">

        <!-- AI 助手 Hero -->
        <div class="ai-hero">
            <div class="d-flex align-items-center">
                <div style="font-size:2.5rem;margin-right:1rem;">🤖</div>
                <div>
                    <h2>AI 智能助手</h2>
                    <p>智能推荐 · 精准搜索 · 订单分析 — 让点餐更简单 🎯</p>
                </div>
            </div>
        </div>

        <!-- Tabs -->
        <ul class="nav nav-tabs ai-tabs mb-3">
            <li class="nav-item"><a class="nav-link active" data-bs-toggle="tab" href="#tabChat">💬 智能推荐</a></li>
            <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#tabSearch">🔍 菜品搜索</a></li>
            <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#tabInsights">📊 订单分析</a></li>
        </ul>

        <div class="tab-content">
            <!-- ========== Tab 1: AI 智能推荐 ========== -->
            <div class="tab-pane fade show active" id="tabChat">
                <div class="row">
                    <div class="col-md-8">
                        <div class="ai-chat-box">
                            <div class="ai-messages" id="aiMessages">
                                <div class="ai-msg bot">
                                    <div class="bubble">
                                        你好！我是 AI 点餐助手。<br><br>
                                        <strong>你可以告诉我：</strong><br>
                                        口味偏好 — "推荐好吃的菜品"<br>
                                        忌口需求 — "不吃辣/素食/清真"<br>
                                        直接提问 — 任何关于点餐的问题<br><br>
                                        <span style="color:#999;font-size:0.85rem;">或者直接点击下方标签快速提问 👇</span>
                                    </div>
                                </div>
                            </div>
                            <div class="ai-loading" id="aiLoading">
                                <div class="spinner"></div> AI 正在思考中...
                            </div>
                            <div class="ai-quick-tags" id="quickTags">
                                <span class="tag" onclick="sendMessage('推荐好吃的菜品')">推荐菜品</span>
                                <span class="tag" onclick="sendMessage('不吃辣，有什么推荐？')">不吃辣</span>
                                <span class="tag" onclick="sendMessage('素食推荐')">素食</span>
                                <span class="tag" onclick="sendMessage('推荐便宜的菜品')">实惠推荐</span>
                                <span class="tag" onclick="sendMessage('有什么招牌菜？')">招牌菜</span>
                            </div>
                            <div class="ai-input-bar">
                                <input type="text" id="aiInput" placeholder="输入你的口味偏好或忌口..." onkeydown="if(event.key==='Enter')sendMessage()">
                                <button onclick="sendMessage()">发送</button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="insight-card" style="background:linear-gradient(135deg,#fff5f5,#fff0f6);">
                            <h5 style="color:#e74c3c;">📋 你的口味档案</h5>
                            <c:if test="${not empty historyDishes}">
                                <p style="font-size:0.88rem;color:#666;margin-bottom:0.5rem;">历史常点菜品：</p>
                                <c:forEach items="${historyDishes}" var="dish">
                                    <span class="badge bg-light text-dark me-1 mb-1" style="border:1px solid #ddd;">${dish}</span>
                                </c:forEach>
                            </c:if>
                            <c:if test="${empty historyDishes}">
                                <p style="font-size:0.88rem;color:#999;margin-bottom:0;">暂无历史订单，试试推荐功能吧！</p>
                            </c:if>
                        </div>

                        <div id="batchCartArea" style="display:none;" class="mb-3">
                            <button class="batch-cart-btn w-100" onclick="batchAddToCart()">🛒 一键加入购物车</button>
                            <p style="font-size:0.78rem;color:#999;margin-top:4px;">将推荐菜品批量加入购物车</p>
                        </div>

                        <div class="card shadow-sm">
                            <div class="card-header bg-danger text-white">
                                <h6 class="mb-0">🏪 营业中店铺</h6>
                            </div>
                            <div class="card-body" style="max-height:280px;overflow-y:auto;">
                                <c:forEach items="${shopList}" var="shop">
                                    <div class="d-flex justify-content-between align-items-center mb-2 pb-2" style="border-bottom:1px solid #f0f0f0;">
                                        <div>
                                            <strong>${shop.shopName}</strong>
                                            <div style="font-size:0.78rem;color:#999;">${shop.shopDesc}</div>
                                        </div>
                                        <a href="food?action=listByShop&shopId=${shop.id}" class="btn btn-outline-danger btn-sm">查看</a>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ========== Tab 2: 智能搜索 ========== -->
            <div class="tab-pane fade" id="tabSearch">
                <div class="row">
                    <div class="col-md-8">
                        <div class="ai-chat-box">
                            <div class="p-3" style="background:#f8f9ff;border-bottom:1px solid #eee;">
                                <div class="input-group">
                                    <input type="text" id="searchInput" class="form-control" placeholder="搜索菜品，如：鸡肉、面条、麻辣..." onkeydown="if(event.key==='Enter')doSearch()" style="border:2px solid #e0e0e0;">
                                    <button class="btn" onclick="doSearch()" style="background:linear-gradient(135deg,#667eea,#764ba2);color:white;font-weight:600;">搜索</button>
                                </div>
                                <div style="margin-top:0.6rem;">
                                    <span class="badge bg-light text-dark me-1" style="cursor:pointer;border:1px solid #ddd;" onclick="quickSearch('鸡肉')">🍗 鸡肉</span>
                                    <span class="badge bg-light text-dark me-1" style="cursor:pointer;border:1px solid #ddd;" onclick="quickSearch('面条')">🍜 面条</span>
                                    <span class="badge bg-light text-dark me-1" style="cursor:pointer;border:1px solid #ddd;" onclick="quickSearch('米饭')">🍚 米饭</span>
                                    <span class="badge bg-light text-dark me-1" style="cursor:pointer;border:1px solid #ddd;" onclick="quickSearch('麻辣')">🌶️ 麻辣</span>
                                    <span class="badge bg-light text-dark me-1" style="cursor:pointer;border:1px solid #ddd;" onclick="quickSearch('素')">🥬 素食</span>
                                    <span class="badge bg-light text-dark me-1" style="cursor:pointer;border:1px solid #ddd;" onclick="quickSearch('鱼')">🐟 鱼</span>
                                </div>
                            </div>
                            <div class="search-results p-3" id="searchResults">
                                <div class="text-center text-muted py-5">
                                    <div style="font-size:3rem;margin-bottom:0.5rem;opacity:0.3;">🔍</div>
                                    <p>输入关键词搜索菜品，AI 智能匹配最相关的结果</p>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card shadow-sm">
                            <div class="card-header bg-success text-white">
                                <h6 class="mb-0">💡 搜索提示</h6>
                            </div>
                            <div class="card-body" style="font-size:0.88rem;color:#666;">
                                <p>🔹 按菜品名搜索：输入菜品名称关键字</p>
                                <p>🔹 按分类搜索：如「川菜」「面食」「烧烤」</p>
                                <p>🔹 按食材搜索：如「鸡肉」「牛肉」「鱼」</p>
                                <p>🔹 按口味搜索：如「麻辣」「清淡」「酸甜」</p>
                                <hr>
                                <p class="text-muted mb-0">系统会智能匹配评分最高的结果，点击即可加入购物车 🛒</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- ========== Tab 3: 订单分析 ========== -->
            <div class="tab-pane fade" id="tabInsights">
                <div class="row">
                    <div class="col-md-8">
                        <div class="ai-chat-box">
                            <div class="p-4 text-center" id="insightsContent">
                                <div id="insightsLoading" style="display:none;">
                                    <div class="spinner" style="display:inline-block;width:24px;height:24px;border:3px solid #eee;border-top-color:#667eea;border-radius:50%;animation:spin 0.8s linear infinite;vertical-align:middle;margin-right:8px;"></div>
                                    正在分析你的订单数据...
                                </div>
                                <div id="insightsResult"></div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card shadow-sm">
                            <div class="card-header bg-info text-white">
                                <h6 class="mb-0">ℹ️ 订单分析</h6>
                            </div>
                            <div class="card-body" style="font-size:0.88rem;color:#666;">
                                <p>系统会自动分析您的历史订单，展示：</p>
                                <p>📊 订单总数与完成情况</p>
                                <p>💰 累计消费金额</p>
                                <p>🏆 最常光顾的店铺</p>
                                <p>⭐ 最常点的菜品</p>
                                <hr>
                                <button class="btn btn-info text-white w-100 fw-bold" onclick="loadInsights()">📊 加载我的订单分析</button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        var recommendedFoods = [];

        // ===== AI 推荐 =====
        function addMessage(text, isUser) {
            var msgs = document.getElementById("aiMessages");
            var div = document.createElement("div");
            div.className = "ai-msg " + (isUser ? "user" : "bot");
            var bubble = document.createElement("div");
            bubble.className = "bubble";

            if (!isUser) {
                var processed = text;
                if (recommendedFoods.length > 0) {
                    for (var i = 0; i < recommendedFoods.length; i++) {
                        var f = recommendedFoods[i];
                        var tag = "<span class=\"food-tag\" onclick=\"addSingleToCart(" + f.id + "," + f.shopId + ")\">"
                                + f.name + " ➕</span>";
                        processed = processed.replace(f.name, tag);
                    }
                }
                if (recommendedFoods.length > 0 && processed.indexOf("推荐清单") >= 0) {
                    processed += "\n\n📌 点击上方菜品名可单个加购，或点击右侧「一键加入购物车」批量添加。";
                    document.getElementById("batchCartArea").style.display = "block";
                }
                bubble.innerHTML = processed.replace(/\n/g, "<br>");
            } else {
                bubble.textContent = text;
            }
            div.appendChild(bubble);
            msgs.appendChild(div);
            msgs.scrollTop = msgs.scrollHeight;
        }

        function sendMessage(msg) {
            var input = document.getElementById("aiInput");
            var text = msg || input.value.trim();
            if (!text) return;
            if (!msg) input.value = "";

            addMessage(text, true);
            document.getElementById("aiLoading").style.display = "block";
            recommendedFoods = [];

            var history = "";
            var historyTags = document.querySelectorAll(".insight-card .badge");
            if (historyTags.length > 0) {
                var names = [];
                for (var i = 0; i < historyTags.length; i++) names.push(historyTags[i].textContent.trim());
                history = names.join("、");
            }

            var xhr = new XMLHttpRequest();
            xhr.open("POST", "ai?action=ask", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    document.getElementById("aiLoading").style.display = "none";
                    if (xhr.status === 200) {
                        try {
                            var data = JSON.parse(xhr.responseText);
                            if (data.success) {
                                if (data.foods && data.foods.length > 0) {
                                    recommendedFoods = data.foods;
                                }
                                addMessage(data.reply, false);
                            } else {
                                addMessage("抱歉，AI 服务出了点问题，请稍后重试。", false);
                            }
                        } catch(e) {
                            addMessage("抱歉，回复解析失败，请重试。", false);
                        }
                    } else {
                        addMessage("网络请求失败，请检查连接。", false);
                    }
                }
            };
            xhr.send("preference=" + encodeURIComponent(text) + "&history=" + encodeURIComponent(history));
        }

        function addSingleToCart(foodId, shopId) {
            var xhr = new XMLHttpRequest();
            xhr.open("GET", "cart?action=add&foodId=" + foodId + "&shopId=" + shopId, true);
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    alert("✅ 已加入购物车！");
                }
            };
            xhr.send();
        }

        function batchAddToCart() {
            if (recommendedFoods.length === 0) { alert("暂无推荐菜品可添加"); return; }
            var added = 0;
            function addNext(index) {
                if (index >= recommendedFoods.length) {
                    alert("✅ 成功将 " + added + " 道推荐菜品加入购物车！\n请前往购物车查看。");
                    return;
                }
                var f = recommendedFoods[index];
                var xhr = new XMLHttpRequest();
                xhr.open("GET", "cart?action=add&foodId=" + f.id + "&shopId=" + f.shopId, true);
                xhr.onreadystatechange = function() {
                    if (xhr.readyState === 4) { added++; addNext(index + 1); }
                };
                xhr.send();
            }
            addNext(0);
        }

        // ===== 智能搜索 =====
        function doSearch() {
            var keyword = document.getElementById("searchInput").value.trim();
            if (!keyword) { alert("请输入搜索关键词"); return; }
            searchFoods(keyword);
        }

        function quickSearch(keyword) {
            document.getElementById("searchInput").value = keyword;
            searchFoods(keyword);
        }

        function searchFoods(keyword) {
            var resultsDiv = document.getElementById("searchResults");
            resultsDiv.innerHTML = "<div class=\"text-center py-4\"><div class=\"spinner\" style=\"display:inline-block;width:20px;height:20px;border:3px solid #eee;border-top-color:#667eea;border-radius:50%;animation:spin 0.8s linear infinite;vertical-align:middle;margin-right:8px;\"></div>搜索中...</div>";

            var xhr = new XMLHttpRequest();
            xhr.open("POST", "ai?action=smartSearch", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    try {
                        var data = JSON.parse(xhr.responseText);
                        if (data.success) {
                            renderSearchResults(data);
                        } else {
                            resultsDiv.innerHTML = "<div class=\"text-center text-muted py-4\">搜索失败，请重试</div>";
                        }
                    } catch(e) {
                        resultsDiv.innerHTML = "<div class=\"text-center text-muted py-4\">解析失败</div>";
                    }
                }
            };
            xhr.send("keyword=" + encodeURIComponent(keyword));
        }

        function renderSearchResults(data) {
            var div = document.getElementById("searchResults");
            if (data.total === 0) {
                div.innerHTML = "<div class=\"text-center text-muted py-5\">"
                    + "<div style=\"font-size:3rem;margin-bottom:0.5rem;opacity:0.3;\">😕</div>"
                    + "<p>没有找到与「" + data.keyword + "」相关的菜品</p>"
                    + "<p style=\"font-size:0.85rem;\">试试其他关键词</p></div>";
                return;
            }
            var html = "<div class=\"d-flex justify-content-between align-items-center mb-2\">"
                + "<span style=\"font-size:0.88rem;color:#666;\">找到 <strong>" + data.total + "</strong> 个结果</span></div>";
            for (var i = 0; i < data.results.length; i++) {
                var r = data.results[i];
                html += "<div class=\"search-item\">"
                    + "<div class=\"d-flex justify-content-between align-items-center\">"
                    + "<div><strong>" + r.name + "</strong>"
                    + "<span class=\"text-danger fw-bold ms-2\">￥" + r.price.toFixed(2) + "</span>"
                    + "</div>"
                    + "<button class=\"btn btn-sm btn-outline-danger\" onclick=\"addSingleToCart(" + r.id + "," + r.shopId + ")\">➕ 加购</button>"
                    + "</div>"
                    + "<div style=\"font-size:0.82rem;color:#999;margin-top:4px;\">"
                    + "🏪 " + r.shopName
                    + (r.category ? " · 📂 " + r.category : "")
                    + " · <span style=\"color:#667eea;\">" + r.reason + "</span>"
                    + "</div></div>";
            }
            div.innerHTML = html;
        }

        // ===== 订单分析 =====
        function loadInsights() {
            document.getElementById("insightsLoading").style.display = "block";
            document.getElementById("insightsResult").innerHTML = "";

            var xhr = new XMLHttpRequest();
            xhr.open("POST", "ai?action=orderInsights", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    document.getElementById("insightsLoading").style.display = "none";
                    if (xhr.status === 200) {
                        try {
                            var data = JSON.parse(xhr.responseText);
                            renderInsights(data);
                        } catch(e) {
                            document.getElementById("insightsResult").innerHTML = "<div class=\"text-muted py-4\">解析失败</div>";
                        }
                    } else {
                        document.getElementById("insightsResult").innerHTML = "<div class=\"text-muted py-4\">请求失败</div>";
                    }
                }
            };
            xhr.send();
        }

        function renderInsights(data) {
            var div = document.getElementById("insightsResult");
            if (!data.success) {
                div.innerHTML = "<div class=\"text-center text-muted py-4\">" + data.message + "</div>";
                return;
            }
            var html = "<div class=\"row g-3 mb-3\">"
                + "<div class=\"col-4\"><div class=\"insight-stat\"><div class=\"num\">" + data.totalOrders + "</div><div class=\"label\">总订单</div></div></div>"
                + "<div class=\"col-4\"><div class=\"insight-stat\"><div class=\"num\">" + data.completedOrders + "</div><div class=\"label\">已完成</div></div></div>"
                + "<div class=\"col-4\"><div class=\"insight-stat\"><div class=\"num\" style=\"font-size:1.4rem;\">￥" + data.totalSpent.toFixed(2) + "</div><div class=\"label\">累计消费</div></div></div>"
                + "</div>"
                + "<div class=\"insight-card\">"
                + "<h5 style=\"color:#e74c3c;\">🏆 你的数据</h5>"
                + "<p><strong>最常光顾：</strong>" + data.favShop + "</p>"
                + "<p><strong>最爱的菜：</strong>" + data.favFood + "</p>"
                + "</div>"
                + "<div class=\"insight-card\" style=\"background:#f0f8ff;border-color:#b8d4f0;\">"
                + "<h5 style=\"color:#2980b9;\">📊 分析报告</h5>"
                + "<p style=\"font-size:0.95rem;line-height:1.8;white-space:pre-wrap;\">" + data.insight + "</p>"
                + "</div>";
            div.innerHTML = html;
        }

        // Auto load insights when tab is shown
        document.querySelector("[data-bs-toggle=tab][href=#tabInsights]").addEventListener("shown.bs.tab", function() {
            var resultDiv = document.getElementById("insightsResult");
            if (!resultDiv.innerHTML.trim()) {
                loadInsights();
            }
        });
    </script>
    <jsp:include page="footer.jsp"/>
</body>
</html>