package com.aigobang.teaching;

import com.aigobang.ai.AnalysisResponse;
import com.aigobang.ai.GameReviewService;
import com.aigobang.ai.KataGoClient;
import com.aigobang.game.GameService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/teaching")
@RequiredArgsConstructor
public class TeachingController {
    private final GameService gameService;
    private final KataGoClient kataGoClient;
    private final GameReviewService gameReviewService;

    @PostMapping("/hint")
    public ResponseEntity<?> hint(@RequestBody Map<String, String> req) {
        UUID gameId = UUID.fromString(req.get("gameId"));
        List<List<String>> moves = gameService.toKataGoMoves(gameId);
        int turn = moves.size();

        AnalysisResponse analysis = kataGoClient.analyze(
                "hint-" + gameId + "-" + turn,
                moves,
                List.of(turn),
                300
        );

        var bestMove = analysis.moveInfos().isEmpty() ? null : analysis.moveInfos().get(0);
        String move = bestMove != null ? (String) bestMove.get("move") : "pass";
        double winrate = bestMove != null ? ((Number) bestMove.get("winrate")).doubleValue() : 0.5;

        String comment = generateHintComment(move, winrate);

        return ResponseEntity.ok(Map.of(
                "suggestedMove", move,
                "winrate", winrate,
                "comment", comment
        ));
    }

    @PostMapping("/review")
    public ResponseEntity<?> review(@RequestBody Map<String, String> req) {
        UUID gameId = UUID.fromString(req.get("gameId"));
        Map<String, Object> reviewData = gameReviewService.analyzeGame(gameId);
        @SuppressWarnings("unchecked")
        List<Map<String, Object>> keyMoves = (List<Map<String, Object>>) reviewData.get("keyMoves");
        String summary = (String) reviewData.get("summary");

        StringBuilder report = new StringBuilder();
        report.append("# AI 复盘报告\n\n");
        report.append(summary).append("\n\n");

        if (keyMoves != null && !keyMoves.isEmpty()) {
            report.append("## 关键手\n\n");
            for (Map<String, Object> km : keyMoves) {
                int moveNumber = (Integer) km.get("moveNumber");
                String type = (String) km.get("type");
                double swing = (Double) km.get("swing");
                String label = switch (type) {
                    case "mistake" -> "失误";
                    case "inaccuracy" -> "缓手";
                    case "good" -> "好手";
                    case "brilliant" -> "妙手";
                    default -> type;
                };
                report.append(String.format("- **第 %d 手**：%s（胜率波动 %.1f%%）\n", moveNumber, label, swing * 100));
            }
        }

        report.append("\n---\n*以上分析由 KataGo AI 引擎提供，仅供参考。*");

        return ResponseEntity.ok(Map.of("report", report.toString()));
    }

    @PostMapping("/chat")
    public ResponseEntity<?> chat(@RequestBody Map<String, String> req) {
        UUID gameId = UUID.fromString(req.get("gameId"));
        String message = req.getOrDefault("message", "");

        String reply;
        if (message.contains("为什么") || message.contains("不好")) {
            reply = "这步棋导致局面变薄，建议考虑在边角扎实定型，再向外扩张。";
        } else if (message.contains("怎么办") || message.contains("怎么下")) {
            reply = "当前局面要点在中腹，建议先占据双方势力的分界线。";
        } else {
            reply = "这是一个有趣的问题。从 AI 分析来看，当前局面的胜率接近五五开，建议稳扎稳打，不要急于挑起复杂战斗。";
        }

        return ResponseEntity.ok(Map.of("reply", reply));
    }

    private String generateHintComment(String move, double winrate) {
        if (move.equals("pass")) {
            return "AI 认为此时停一手是最佳选择。";
        }
        double pct = winrate * 100;
        if (pct > 55) {
            return "推荐下在 " + move + "，这个选点能扩大优势，当前胜率约 " + String.format("%.1f", pct) + "% 。";
        } else if (pct > 45) {
            return "推荐下在 " + move + "，局面胶着，这手棋能保持均衡，当前胜率约 " + String.format("%.1f", pct) + "% 。";
        } else {
            return "推荐下在 " + move + "，局面稍劣，需要积极反击，当前胜率约 " + String.format("%.1f", pct) + "% 。";
        }
    }
}
