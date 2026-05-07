package com.aigobang.game.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "games")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Game {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false)
    private String blackPlayer;

    @Column(nullable = false)
    private String whitePlayer;

    @Column(nullable = false)
    @Builder.Default
    private int boardSize = 19;

    @Column(nullable = false)
    @Builder.Default
    private String rules = "chinese";

    @Column(nullable = false, precision = 3, scale = 1)
    @Builder.Default
    private BigDecimal komi = new BigDecimal("7.5");

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private GameStatus status = GameStatus.ONGOING;

    private String result;

    @Column(columnDefinition = "TEXT")
    private String sgf;

    @CreationTimestamp
    private Instant createdAt;

    private Instant endedAt;
}
