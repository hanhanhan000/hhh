package com.takeout.util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * AI 工具类 - 调用 OpenRouter API (统一接入多个大模型)
 * 
 * 免费模型推荐: mistralai/mistral-7b-instruct, google/gemma-7b-it, meta-llama/llama-3.1-8b-instruct
 * 注册获取 API Key: https://openrouter.ai/keys
 *
 * API Key 配置方式（按优先级）：
 *   1. JVM 系统属性：启动时添加 -Dai.api.key=你的密钥
 *   2. 环境变量：设置 AI_API_KEY=你的密钥
 *   3. 均未配置时自动降级为本地智能推荐（基于数据库真实数据）
 */
public class AIUtil {

    private static final String API_KEY;
    private static boolean mockMode = false;

    static {
        String key = System.getProperty("ai.api.key");
        if (key == null || key.isEmpty()) {
            key = System.getenv("AI_API_KEY");
        }
        if (key != null && !key.isEmpty() && !key.contains("在此填入")) {
            API_KEY = key;
        } else {
            API_KEY = "";
            mockMode = true;
        }
    }

    private static final String MODEL = "mistralai/mistral-7b-instruct";

    /** 是否处于离线模拟模式 */
    public static boolean isMockMode() {
        return mockMode;
    }

    /**
     * 调用 OpenRouter API 进行对话
     * @param userMessage 用户消息
     * @return AI 回复文本
     */
    public static String chat(String userMessage) {
        if (mockMode) {
            return "";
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
                    escapeJson(userMessage) + "\"}],\"temperature\":0.7,\"max_tokens\":1024}";

            try (OutputStream os = conn.getOutputStream()) {
                os.write(body.getBytes("UTF-8"));
            }

            StringBuilder resp = new StringBuilder();
            try (BufferedReader br = new BufferedReader(new InputStreamReader(conn.getInputStream(), "UTF-8"))) {
                String line;
                while ((line = br.readLine()) != null) resp.append(line);
            }

            String content = extractContent(resp.toString());
            if (content != null && !content.isEmpty()) {
                return content;
            }
            return "";
        } catch (Exception e) {
            System.err.println("[AIUtil] OpenRouter API 调用失败: " + e.getMessage());
            return "";
        }
    }

    /**
     * 从 OpenAI 格式的 JSON 响应中提取 content 字段
     */
    private static String extractContent(String json) {
        try {
            String search = "\"content\":\"";
            int start = json.indexOf(search);
            if (start < 0) {
                // 尝试查找 content 后跟转义引号的场景
                search = "\"content\": \"";
                start = json.indexOf(search);
                if (start < 0) return null;
            }
            start += search.length();
            StringBuilder sb = new StringBuilder();
            while (start < json.length()) {
                char c = json.charAt(start);
                if (c == '\\') {
                    start++;
                    if (start < json.length()) {
                        char next = json.charAt(start);
                        switch (next) {
                            case 'n': sb.append('\n'); break;
                            case 'r': sb.append('\r'); break;
                            case 't': sb.append('\t'); break;
                            case '"': sb.append('"'); break;
                            case '\\': sb.append('\\'); break;
                            default: sb.append(next); break;
                        }
                    }
                } else if (c == '"') {
                    break;
                } else {
                    sb.append(c);
                }
                start++;
            }
            return sb.toString();
        } catch (Exception e) {
            System.err.println("[AIUtil] JSON 解析失败: " + e.getMessage());
            return null;
        }
    }

    /**
     * 生成菜品简介（本地算法，不依赖 API）
     */
    public static String generateDescription(String foodName, String ingredients, String category) {
        StringBuilder sb = new StringBuilder();
        sb.append("【菜品简介】").append(foodName);
        if (ingredients != null && !ingredients.isEmpty()) {
            sb.append("，精选").append(ingredients).append("为主料");
        } else {
            sb.append("，选用新鲜优质食材");
        }
        sb.append("，经大厨精心烹制，口感鲜美，营养丰富。\n");

        if (category != null && !category.isEmpty()) {
            sb.append("【口味标签】").append(category).append("风味，老少皆宜\n");
        } else {
            sb.append("【口味标签】咸鲜适中，老少皆宜\n");
        }

        sb.append("【推荐话术】🔥 人气推荐！").append(foodName).append("限时热卖中！\n");
        sb.append("【食材说明】主料：").append(ingredients != null && !ingredients.isEmpty() ? ingredients : "新鲜食材")
          .append("，配以秘制酱料，新鲜现做。");
        return sb.toString();
    }

    private static String escapeJson(String s) {
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
