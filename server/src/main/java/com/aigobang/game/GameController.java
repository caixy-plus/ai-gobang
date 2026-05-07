package com.aigobang.game;

import com.aigobang.ai.KataGoClient;
import com.aigobang.game.model.*;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/games")
@RequiredArgsConstructor
public class GameController {
    private final GameService gameService;
    private final KataGoClient kataGoClient;

    @PostMapping
    public ResponseEntity<Game> createGame(@RequestBody Map<String, String> req) {
        String black = req.getOrDefault("blackPlayer", "human");
        String white = req.getOrDefault("whitePlayer", "katago");
        Game game = gameService.createGame(black, white);
        return ResponseEntity.ok(game);
    }

    @GetMapping("/{id}")
    public ResponseEntity<Game> getGame(@PathVariable UUID id) {
        return gameService.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/{id}/moves")
    public ResponseEntity<List<Move>> getMoves(@PathVariable UUID id) {
        return ResponseEntity.ok(gameService.getMoves(id));
    }

    @PostMapping("/{id}/moves")
    public ResponseEntity<?> makeMove(@PathVariable UUID id,
                                       @RequestBody Map<String, Object> req) {
        String colorStr = (String) req.get("color");
        int x = (int) req.get("x");
        int y = (int) req.get("y");
        StoneColor color = StoneColor.valueOf(colorStr);
        Move move = gameService.makeMove(id, color, x, y);
        return ResponseEntity.ok(move);
    }

    @PostMapping("/{id}/ai-move")
    public ResponseEntity<?> aiMove(@PathVariable UUID id) {
        List<List<String>> moves = gameService.toKataGoMoves(id);
        StoneColor next = gameService.nextColor(id);
        String moveCoord = kataGoClient.genmove(moves, next.name());
        if ("pass".equals(moveCoord)) {
            return ResponseEntity.ok(Map.of("move", "pass"));
        }
        int[] xy = sgfToCoord(moveCoord);
        Move move = gameService.makeMove(id, next, xy[0], xy[1]);
        return ResponseEntity.ok(move);
    }

    private int[] sgfToCoord(String sgf) {
        char col = Character.toUpperCase(sgf.charAt(0));
        if (col > 'I') col--;
        int x = col - 'A';
        int y = Integer.parseInt(sgf.substring(1)) - 1;
        return new int[]{x, y};
    }
}
