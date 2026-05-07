package com.aigobang.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.socket.config.annotation.*;

@Configuration
@EnableWebSocket
public class WebSocketConfig implements WebSocketConfigurer {
    private final com.aigobang.ws.GameWebSocketHandler gameHandler;

    public WebSocketConfig(com.aigobang.ws.GameWebSocketHandler gameHandler) {
        this.gameHandler = gameHandler;
    }

    @Override
    public void registerWebSocketHandlers(WebSocketHandlerRegistry registry) {
        registry.addHandler(gameHandler, "/ws/game/*")
                .setAllowedOrigins("*");
    }
}
