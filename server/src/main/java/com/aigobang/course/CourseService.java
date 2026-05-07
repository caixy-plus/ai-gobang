package com.aigobang.course;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.RequiredArgsConstructor;
import lombok.SneakyThrows;
import org.springframework.stereotype.Service;

import java.util.*;

@Service
@RequiredArgsConstructor
public class CourseService {
    private final CourseRepository courseRepository;
    private final ObjectMapper objectMapper = new ObjectMapper();

    public List<CourseProblem> listAll() {
        return courseRepository.findAll();
    }

    public List<CourseProblem> listByType(String type) {
        return courseRepository.findByType(type);
    }

    public Optional<CourseProblem> findById(UUID id) {
        return courseRepository.findById(id);
    }

    @SneakyThrows
    public Map<String, Object> submit(UUID problemId, List<Map<String, Object>> userMoves) {
        CourseProblem problem = courseRepository.findById(problemId)
                .orElseThrow(() -> new IllegalArgumentException("Problem not found"));

        List<List<Object>> correctMoves = objectMapper.readValue(
                problem.getAnswerMoves(), new TypeReference<>() {}
        );

        boolean correct = compareMoves(userMoves, correctMoves);

        return Map.of(
                "correct", correct,
                "explanation", problem.getExplanation() != null ? problem.getExplanation() : "",
                "answerMoves", correctMoves
        );
    }

    private boolean compareMoves(List<Map<String, Object>> userMoves, List<List<Object>> correctMoves) {
        if (userMoves == null || userMoves.size() != correctMoves.size()) {
            return false;
        }
        for (int i = 0; i < correctMoves.size(); i++) {
            List<Object> expected = correctMoves.get(i);
            Map<String, Object> actual = userMoves.get(i);
            if (expected.size() < 3) return false;
            String expColor = expected.get(0).toString();
            int expX = ((Number) expected.get(1)).intValue();
            int expY = ((Number) expected.get(2)).intValue();

            String actColor = actual.get("color") != null ? actual.get("color").toString() : "";
            int actX = actual.get("x") != null ? ((Number) actual.get("x")).intValue() : -1;
            int actY = actual.get("y") != null ? ((Number) actual.get("y")).intValue() : -1;

            if (!expColor.equalsIgnoreCase(actColor) || expX != actX || expY != actY) {
                return false;
            }
        }
        return true;
    }
}
