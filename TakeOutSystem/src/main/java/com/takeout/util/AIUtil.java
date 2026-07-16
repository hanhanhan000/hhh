package com.takeout.util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * AI 工具类 - 调用 OpenRouter API (统一接入多个大模型)
 * 免费模型推荐: mistralai/mistral-7b-instruct, google/gemma-7b-it, meta-llama/llama-3.1-8b-instruct
 * 注册获取 API Key: https://openrouter.ai/keys
 *
 * API Key 配置方式（按优先级）：
 *   1. JVM 系统属性：启动时添加 -Dai.api.key=你的密钥
 *   2. 环境变量：设置 AI_API_KEY=你的密钥
 *   3. 均未配置时自动使用模拟回复模式（适合答辩演示）
 */
public class AIUtil {

    // ========== API Key 动态加载（不再硬编码） ==========
    private static final String API_KEY;

    static {
        String key = System.getProperty("ai.api.key");
        if (key == null || key.isEmpty()) {
            key = System.getenv("AI_API_KEY");
        }
        API_KEY = (key != null) ? key : "在此填入";
    }
    // ========================================================

    private static final String MODEL = "mistralai/mistral-7b-instruct";

    public static String chat(String userMessage) {
        if (API_KEY.contains("在此填入")) {
            return mockResponse(userMessage);
        }
        try {
            URL url = new URL("https://openrouter.ai/api/v1/chat/completions");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("Authorization", "Bearer " + API_KEY);
            conn.setRequestProperty("HTTP-Referer", "http://localhost:8080");
            conn.setDoOutput(true);
            conn.setConnectTimeout(15000);
            conn.setReadTimeout(60000);

            String body = "{\"model\":\"" + MODEL + "\",\"messages\":[{\"role\":\"user\",\"content\":\"" +
                    escapeJson(userMessage) + "\"}],\"temperature\":0.7,\"max_tokens\":800}";

            try (OutputStream os = conn.getOutputStream()) {
                os.write(body.getBytes("UTF-8"));
            }

            StringBuilder resp = new StringBuilder();
            try (BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream(), "UTF-8"))) {
                String line;
                while ((line = br.readLine()) != null) resp.append(line);
            }

            return extractJsonValue(resp.toString(), "content");
        } catch (Exception e) {
            e.printStackTrace();
            return "【AI 服务暂时不可用，请检查网络或 API 配置】\n" + mockResponse(userMessage);
        }
    }

    private static String mockResponse(String userMessage) {
        if (userMessage.contains("推荐菜品") || userMessage.contains("推荐")) {
            return "【推荐清单】\n" +
                   "1. 鱼香肉丝饭 - 老王快餐 - ￥18.00 - 酸甜可口，经典盖浇饭\n" +
                   "2. 宫保鸡丁饭 - 老王快餐 - ￥20.00 - 爽口鸡丁搭配米饭\n" +
                   "3. 麻婆豆腐 - 川味小馆 - ￥22.00 - 正宗川味，麻辣鲜香\n" +
                   "4. 西红柿鸡蛋面 - 老王快餐 - ￥15.00 - 家常美味\n\n" +
                   "【推荐总结】为您精选了 4 道人气菜品，涵盖盖浇饭和面食，丰俭由人！";
        }
        if (userMessage.contains("不吃辣")) {
            return "【推荐清单】\n" +
                   "1. 鱼香肉丝饭 - 老王快餐 - ￥18.00 - 酸甜口味，不辣\n" +
                   "2. 西红柿鸡蛋面 - 老王快餐 - ￥15.00 - 清淡可口\n" +
                   "3. 回锅肉 - 川味小馆 - ￥35.00 - 咸香口味，微辣可免\n\n" +
                   "【推荐总结】已避开辣味菜品，为您推荐 3 道不辣的美食！";
        }
        if (userMessage.contains("素食") || userMessage.contains("素")) {
            return "【推荐清单】\n" +
                   "1. 麻婆豆腐 - 川味小馆 - ￥22.00 - 豆腐素菜，可口下饭\n" +
                   "2. 西红柿鸡蛋面 - 老王快餐 - ￥15.00 - 清爽素面\n\n" +
                   "【推荐总结】为您推荐 2 道素食菜品！";
        }
        if (userMessage.contains("清真")) {
            return "【推荐清单】\n" +
                   "1. 西红柿鸡蛋面 - 老王快餐 - ￥15.00\n" +
                   "2. 鱼香肉丝饭 - 老王快餐 - ￥18.00\n\n" +
                   "【推荐总结】已筛选适合的清真菜品！";
        }
        if (userMessage.contains("生成简介")) {
            String[] parts = userMessage.split("\\|");
            if (parts.length >= 3) {
                String dishName = parts[1].trim();
                String ingredients = parts[2].trim();
                return "【菜品简介】" + dishName + "，精选" + ingredients + "为主料，"
                        + "经大厨精心烹制，口感鲜美，营养丰富。\n"
                        + "【口味标签】咸鲜适中，老少皆宜\n"
                        + "【推荐话术】🔥 人气推荐！" + dishName + "限时热卖中！\n"
                        + "【食材说明】主料：" + ingredients + "，配以秘制酱料，新鲜现做。";
            }
            return "【菜品简介】选用新鲜食材，精心烹制，口感绝佳。\n【口味标签】家常美味\n【推荐话术】快来品尝吧！";
        }
        return "您好！我是 AI 点餐助手。您可以告诉我您的口味偏好（如不吃辣、素食、清真等），"
                + "我可以为您推荐合适的菜品。商家也可以输入菜品名称让 AI 生成菜品文案。";
    }

    private static String extractJsonValue(String json, String key) {
        String search = "\"" + key + "\"";
        int idx = json.indexOf(search);
        if (idx < 0) return "";
        idx = json.indexOf(":", idx + search.length());
        if (idx < 0) return "";
        idx++;
        while (idx < json.length() && json.charAt(idx) == ' ') idx++;
        if (idx >= json.length()) return "";
        char quote = json.charAt(idx);
        if (quote == '"') {
            idx++;
            StringBuilder sb = new StringBuilder();
            while (idx < json.length()) {
                char c = json.charAt(idx);
                if (c == '\\') { idx++; if (idx < json.length()) sb.append(json.charAt(idx)); }
                else if (c == '"') break;
                else sb.append(c);
                idx++;
            }
            return sb.toString();
        } else {
            StringBuilder sb = new StringBuilder();
            while (idx < json.length() && json.charAt(idx) != ',' && json.charAt(idx) != '}') {
                sb.append(json.charAt(idx)); idx++;
            }
            return sb.toString().trim();
        }
    }

    private static String escapeJson(String s) {
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t");
    }
}