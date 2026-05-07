package com.aigobang.ai;

import com.aigobang.game.GameService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/analyze")
@RequiredArgsConstructor
public class AnalysisController {
    private final GameService gameService;
    private final KataGoClient kataGoClient;
    private final GameReviewService gameReviewService;

    @PostMapping("/position")
    public ResponseEntity<?> analyzePosition(@RequestBody Map<String, String> req) {
        UUID gameId = UUID.fromString(req.get("gameId"));
        List<List<String>> moves = gameService.toKataGoMoves(gameId);
        int turn = moves.size();

        AnalysisResponse resp = kataGoClient.analyze(
                "analyze-" + gameId + "-" + turn,
                moves,
                List.of(turn),
                500
        );
        return ResponseEntity.ok(resp);
    }

    @PostMapping("/game")
    public ResponseEntity<?> analyzeGame(@RequestBody Map<String, String> req) {
        UUID gameId = UUID.fromString(req.get("gameId"));
        Map<String, Object> result = gameReviewService.analyzeGame(gameId);
        return ResponseEntity.ok(result);
    }
}
