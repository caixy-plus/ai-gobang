package com.aigobang.game.model;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "moves")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Move {
    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false)
    private UUID gameId;

    @Column(nullable = false)
    private int moveNumber;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 1)
    private StoneColor color;

    @Column(nullable = false)
    private int x;

    @Column(nullable = false)
    private int y;

    @CreationTimestamp
    private Instant timestamp;
}
