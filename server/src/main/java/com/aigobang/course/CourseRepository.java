package com.aigobang.course;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface CourseRepository extends JpaRepository<CourseProblem, UUID> {
    List<CourseProblem> findByType(String type);
    List<CourseProblem> findByDifficulty(String difficulty);
    List<CourseProblem> findByTypeAndDifficulty(String type, String difficulty);
}
