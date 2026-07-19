<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>AI 智能点餐推荐</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="static/css/style.css">
    <style>
        .ai-hero {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border-radius: 16px;
            padding: 2.5rem;
            margin-bottom: 2rem;
        }
        .ai-hero h2 {
            font-size: 1.8rem;
            font-weight: 700;
        }
        .ai-hero p {
            opacity: 0.9;
            margin-bottom: 0;
        }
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
        .ai-msg {
            margin-bottom: 1rem;
            display: flex;
        }
        .ai-msg.bot {
            justify-content: flex-start;
        }
        .ai-msg.user {
            justify-content: flex-end;
        }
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
        .ai-msg .bubble .food-tag:hover {
            background: #ffe69c;
        }
        .ai-input-bar {
            display: flex;
            padding: 1rem;
            border-top: 1px solid #eee;
            background: white;
        }
        .ai-input-bar input {
            flex: 1;
            border: 2px solid #e0e0e0;
            border-radius: 8px;
            padding: 0.6rem 1rem;
            font-size: 0.95rem;
            outline: none;
        }
        .ai-input-bar input:focus {
            border-color: #667eea;
        }
        .ai-input-bar button {
            margin-left: 0.5rem;
            padding: 0.6rem 1.5rem;
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
        }
        .ai-input-bar button:hover {
            opacity: 0.9;
        }
        .ai-quick-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 0.5rem;
            padding: 0.8rem 1rem;
            background: white;
            border-top: 1px solid #f0f0f0;
        }
        .ai-quick-tags .tag {
            padding: 0.3rem 0.8rem;
            border-radius: 20px;
            font-size: 0.82rem;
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
        .ai-add-cart-btn {
            display: inline-block;
            background: #e74c3c;
            color: white;
            padding: 2px 10px;
            border-radius: 4px;
            font-size: 0.8rem;
            cursor: pointer;
            border: none;
            margin-left: 4px;
        }
        .ai-add-cart-btn:hover {
            background: #c0392b;
        }
        .ai-recommend-summary {
            background: linear-gradient(135deg, #fff5f5, #fff0f6);
            border-radius: 12px;
            padding: 1.2rem;
            margin-bottom: 1.5rem;
            border: 1px solid #ffd6d6;
        }
        .ai-recommend-summary h5 {
            color: #e74c3c;
        }
        .ai-loading {
            display: none;
            text-align: center;
            padding: 1rem;
            color: #999;
        }
        .ai-loading .spinner {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 3px solid #eee;
            border-top-color: #667eea;
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
            vertical-align: middle;
            margin-right: 8px;
        }
        @keyframes spin { to { transform: rotate(360deg); } }
        .batch-cart-btn {
            display: none;
            background: linear-gradient(135deg, #e74c3c, #c0392b);
            color: white;
            border: none;
            border-radius: 8px;
            padding: 0.6rem 1.2rem;
            font-weight: 600;
            cursor: pointer;
            margin-top: 0.5rem;
        }
        .batch-cart-btn:hover { opacity: 0.9; }
    </style>
</head>
<body>
    <jsp:include page="header.jsp"/>
    <div class="container mt-4">
        <!-- AI 推荐 Hero -->
        <div class="ai-hero">
            <div class="d-flex align-items-center">
                <div style="font-size:2.5rem;margin-right:1rem;">🤖</div>
                <div>
                    <h2>AI 智能点餐推荐</h2>
                    <p>告诉我想吃什么，AI 帮你推荐最合适的菜品 🎯</p>
                </div>
            </div>
        </div>

        <div class="row">
            <!-- 左侧：AI 聊天 -->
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
                        <span class="tag" onclick="sendMessage('清真推荐')">清真</span>
                        <span class="tag" onclick="sendMessage('推荐便宜的菜品')">实惠推荐</span>
                    </div>
                    <div class="ai-input-bar">
                        <input type="text" id="aiInput" placeholder="输入你的口味偏好或忌口..." onkeydown="if(event.key==='Enter')sendMessage()">
                        <button onclick="sendMessage()">发送</button>
                    </div>
                </div>
            </div>

            <!-- 右侧：推荐结果 + 历史信息 -->
            <div class="col-md-4">
                <!-- 用户历史常点 -->
                <div class="ai-recommend-summary">
                    <h5>你的口味档案</h5>
                    <c:if test="${not empty historyDishes}">
                        <p style="font-size:0.9rem;color:#666;margin-bottom:0.5rem;">历史常点菜品：</p>
                        <c:forEach items="${historyDishes}" var="dish">
                            <span class="badge bg-light text-dark me-1 mb-1" style="border:1px solid #ddd;">${dish}</span>
                        </c:forEach>
                    </c:if>
                    <c:if test="${empty historyDishes}">
                        <p style="font-size:0.9rem;color:#999;margin-bottom:0;">暂无历史订单，试试推荐功能吧！</p>
                    </c:if>
                </div>

                <!-- 一键加购按钮 -->
                <div id="batchCartArea" style="display:none;">
                    <button class="batch-cart-btn" id="batchCartBtn" onclick="batchAddToCart()">
                        🛒 一键加入购物车
                    </button>
                    <p style="font-size:0.8rem;color:#999;margin-top:4px;">将推荐菜品批量加入购物车</p>
                </div>

                <!-- 营业中店铺 -->
                <div class="card shadow-sm">
                    <div class="card-header bg-danger text-white">
                        <h6 class="mb-0">🏪 营业中店铺</h6>
                    </div>
                    <div class="card-body" style="max-height:300px;overflow-y:auto;">
                        <c:forEach items="${shopList}" var="shop">
                            <div class="d-flex justify-content-between align-items-center mb-2 pb-2" style="border-bottom:1px solid #f0f0f0;">
                                <div>
                                    <strong>${shop.shopName}</strong>
                                    <div style="font-size:0.8rem;color:#999;">${shop.shopDesc}</div>
                                </div>
                                <a href="food?action=listByShop&shopId=${shop.id}" class="btn btn-outline-danger btn-sm">查看</a>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        var recommendedFoods = []; // AI 推荐菜品列表 {id, shopId, name}

        function addMessage(text, isUser) {
            var msgs = document.getElementById("aiMessages");
            var div = document.createElement("div");
            div.className = "ai-msg " + (isUser ? "user" : "bot");
            var bubble = document.createElement("div");
            bubble.className = "bubble";

            if (!isUser) {
                // 将菜品名替换为可点击标签
                var processed = text;
                if (recommendedFoods.length > 0) {
                    for (var i = 0; i < recommendedFoods.length; i++) {
                        var f = recommendedFoods[i];
                        var tag = '<span class="food-tag" onclick="addSingleToCart(' + f.id + ',' + f.shopId + ')">'
                                + f.name + ' ➕</span>';
                        processed = processed.replace(f.name, tag);
                    }
                }
                // 添加批量加购提示
                if (recommendedFoods.length > 0 && processed.indexOf("推荐清单") >= 0) {
                    processed += '\n\n📌 点击上方菜品名可单个加购，或点击右侧「一键加入购物车」批量添加。';
                    document.getElementById("batchCartArea").style.display = "block";
                }
                bubble.innerHTML = processed.replace(/\n/g, '<br>');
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
            var historyTags = document.querySelectorAll(".ai-recommend-summary .badge");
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
            if (recommendedFoods.length === 0) {
                alert("暂无推荐菜品可添加");
                return;
            }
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
                    if (xhr.readyState === 4) {
                        added++;
                        addNext(index + 1);
                    }
                };
                xhr.send();
            }
            addNext(0);
        }
    </script>
    <jsp:include page="footer.jsp"/>
</body>
</html>