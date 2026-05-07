package com.aigobang.ai;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.List;
import java.util.Map;

@Component
public class KataGoClient {
    private final RestClient restClient;

    public KataGoClient(@Value("${katago.gateway-url}") String gatewayUrl) {
        this.restClient = RestClient.builder()
                .baseUrl(gatewayUrl)
                .build();
    }

    public AnalysisResponse analyze(String reqId, List<List<String>> moves,
                                     List<Integer> analyzeTurns, int maxVisits) {
        Map<String, Object> body = Map.of(
                "id", reqId,
                "moves", moves,
                "rules", "chinese",
                "komi", 7.5,
                "boardXSize", 19,
                "boardYSize", 19,
                "analyzeTurns", analyzeTurns,
                "maxVisits", maxVisits
        );
        return restClient.post()
                .uri("/analyze")
                .contentType(MediaType.APPLICATION_JSON)
                .body(body)
                .retrieve()
                .body(AnalysisResponse.class);
    }

    public AnalysisResponse[] analyzeBatch(String reqId, List<List<String>> moves,
                                              List<Integer> analyzeTurns, int maxVisits) {
        Map<String, Object> body = Map.of(
                "id", reqId,
                "moves", moves,
                "rules", "chinese",
                "komi", 7.5,
                "boardXSize", 19,
                "boardYSize", 19,
                "analyzeTurns", analyzeTurns,
                "maxVisits", maxVisits
        );
        return restClient.post()
                .uri("/analyze/batch")
                .contentType(MediaType.APPLICATION_JSON)
                .body(body)
                .retrieve()
                .body(AnalysisResponse[].class);
    }

    public String genmove(List<List<String>> moves, String color) {
        Map<String, Object> body = Map.of(
                "moves", moves,
                "color", color
        );
        Map<?, ?> resp = restClient.post()
                .uri("/genmove")
                .contentType(MediaType.APPLICATION_JSON)
                .body(body)
                .retrieve()
                .body(Map.class);
        return (String) resp.get("move");
    }
}
