package com.aigobang.ai;

import java.util.List;
import java.util.Map;

public record AnalysisResponse(
    String id,
    List<Map<String, Object>> moveInfos,
    Map<String, Object> rootInfo
) {}
