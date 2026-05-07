package com.aigobang.course;

import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/courses")
@RequiredArgsConstructor
public class CourseController {
    private final CourseService courseService;

    @GetMapping
    public ResponseEntity<List<CourseProblem>> list(
            @RequestParam(required = false) String type,
            @RequestParam(required = false) String difficulty) {
        List<CourseProblem> result;
        if (type != null && difficulty != null) {
            result = courseService.listByType(type);
            result = result.stream()
                    .filter(p -> p.getDifficulty().equalsIgnoreCase(difficulty))
                    .toList();
        } else if (type != null) {
            result = courseService.listByType(type);
        } else if (difficulty != null) {
            result = courseService.listAll().stream()
                    .filter(p -> p.getDifficulty().equalsIgnoreCase(difficulty))
                    .toList();
        } else {
            result = courseService.listAll();
        }
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{id}")
    public ResponseEntity<CourseProblem> get(@PathVariable UUID id) {
        return courseService.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/{id}/submit")
    public ResponseEntity<?> submit(
            @PathVariable UUID id,
            @RequestBody Map<String, List<Map<String, Object>>> req) {
        List<Map<String, Object>> moves = req.get("moves");
        Map<String, Object> result = courseService.submit(id, moves);
        return ResponseEntity.ok(result);
    }

    @GetMapping("/progress")
    public ResponseEntity<?> progress() {
        return ResponseEntity.ok(Map.of(
                "totalProblems", courseService.listAll().size(),
                "solvedCount", 0,
                "accuracy", 0.0
        ));
    }
}
