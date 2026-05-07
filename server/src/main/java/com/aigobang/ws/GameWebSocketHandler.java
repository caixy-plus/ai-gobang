package com.aigobang.ws;

import com.aigobang.game.GameService;
import com.aigobang.game.model.StoneColor;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.*;
import org.springframework.web.socket.handler.TextWebSocketHandler;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

@Component
@RequiredArgsConstructor
public class GameWebSocketHandler extends TextWebSocketHandler {
    private final GameService gameService;
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final Map<UUID, Set<WebSocketSession>> sessionsByGame = new ConcurrentHashMap<>();

    @Override
    public void afterConnectionEstablished(WebSocketSession session) throws Exception {
        UUID gameId = extractGameId(session);
        sessionsByGame.computeIfAbsent(gameId, k -> ConcurrentHashMap.newKeySet()).add(session);
    }

    @Override
    protected void handleTextMessage(WebSocketSession session, TextMessage message) throws Exception {
        Map<String, Object> payload = objectMapper.readValue(message.getPayload(), Map.class);
        String type = (String) payload.get("type");
        UUID gameId = extractGameId(session);

        if ("MOVE".equals(type)) {
            String color = (String) payload.get("color");
            int x = (int) payload.get("x");
            int y = (int) payload.get("y");
            var move = gameService.makeMove(gameId, StoneColor.valueOf(color), x, y);
            broadcast(gameId, Map.of("type", "MOVE", "move", move));
        }
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) throws Exception {
        UUID gameId = extractGameId(session);
        Set<WebSocketSession> set = sessionsByGame.get(gameId);
        if (set != null) set.remove(session);
    }

    private UUID extractGameId(WebSocketSession session) {
        String path = session.getUri().getPath();
        String idStr = path.substring(path.lastIndexOf('/') + 1);
        return UUID.fromString(idStr);
    }

    public void broadcast(UUID gameId, Object message) throws Exception {
        String json = objectMapper.writeValueAsString(message);
        TextMessage tm = new TextMessage(json);
        Set<WebSocketSession> sessions = sessionsByGame.getOrDefault(gameId, Set.of());
        for (WebSocketSession s : sessions) {
            if (s.isOpen()) s.sendMessage(tm);
        }
    }
}
