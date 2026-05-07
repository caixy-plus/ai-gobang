package com.aigobang.ai;

import com.aigobang.game.GameService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
@RequiredArgsConstructor
public class GameReviewService {
    private final GameService gameService;
    private final KataGoClient kataGoClient;

    public Map<String, Object> analyzeGame(UUID gameId) {
        List<List<String>> moves = gameService.toKataGoMoves(gameId);
        int n = moves.size();
        if (n == 0) {
            return Map.of("winrateCurve", List.of(), "keyMoves", List.of(), "summary", "空棋谱，无数据。");
        }

        List<Integer> analyzeTurns = new ArrayList<>();
        for (int i = 0; i <= n; i++) {
            analyzeTurns.add(i);
        }

        AnalysisResponse[] results = kataGoClient.analyzeBatch(
                "review-" + gameId, moves, analyzeTurns, 200
        );

        List<Map<String, Object>> winrateCurve = new ArrayList<>();
        List<Map<String, Object>> keyMoves = new ArrayList<>();

        double prevWinrate = 0.5;
        for (int i = 0; i < results.length; i++) {
            var rootInfo = results[i].rootInfo();
            double winrate = rootInfo != null && rootInfo.get("winrate") != null
                    ? ((Number) rootInfo.get("winrate")).doubleValue()
                    : 0.5;
            double scoreLead = rootInfo != null && rootInfo.get("scoreLead") != null
                    ? ((Number) rootInfo.get("scoreLead")).doubleValue()
                    : 0.0;

            winrateCurve.add(Map.of(
                    "moveNumber", i,
                    "winrate", winrate,
                    "scoreLead", scoreLead
            ));

            if (i > 0) {
                double swing = Math.abs(winrate - prevWinrate);
                if (swing > 0.10) {
                    String type = winrate > prevWinrate
                            ? (swing > 0.20 ? "brilliant" : "good")
                            : (swing > 0.20 ? "mistake" : "inaccuracy");
                    keyMoves.add(Map.of(
                            "moveNumber", i,
                            "type", type,
                            "swing", swing,
                            "winrate", winrate
                    ));
                }
            }
            prevWinrate = winrate;
        }

        String summary = generateSummary(winrateCurve, keyMoves);
        return Map.of(
                "winrateCurve", winrateCurve,
                "keyMoves", keyMoves,
                "summary", summary
        );
    }

    private String generateSummary(List<Map<String, Object>> curve, List<Map<String, Object>> keys) {
        if (curve.isEmpty()) return "暂无分析数据。";
        double start = (Double) curve.get(0).get("winrate");
        double end = (Double) curve.get(curve.size() - 1).get("winrate");
        long mistakeCount = keys.stream().filter(k -> "mistake".equals(k.get("type"))).count();
        long goodCount = keys.stream().filter(k -> "good".equals(k.get("type")) || "brilliant".equals(k.get("type"))).count();
        return String.format(
                "本局开盘黑方胜率约 %.1f%%，终局约 %.1f%%。共发现 %d 个关键失误，%d 个好手。",
                start * 100, end * 100, mistakeCount, goodCount
        );
    }
}
