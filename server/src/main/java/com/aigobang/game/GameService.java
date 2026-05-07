package com.aigobang.game;

import com.aigobang.game.model.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
@RequiredArgsConstructor
public class GameService {
    private final GameRepository gameRepository;
    private final MoveRepository moveRepository;

    @Transactional
    public Game createGame(String blackPlayer, String whitePlayer) {
        Game game = Game.builder()
                .blackPlayer(blackPlayer)
                .whitePlayer(whitePlayer)
                .build();
        return gameRepository.save(game);
    }

    public Optional<Game> findById(UUID gameId) {
        return gameRepository.findById(gameId);
    }

    public List<Move> getMoves(UUID gameId) {
        return moveRepository.findByGameIdOrderByMoveNumberAsc(gameId);
    }

    @Transactional
    public Move makeMove(UUID gameId, StoneColor color, int x, int y) {
        Game game = gameRepository.findById(gameId)
                .orElseThrow(() -> new IllegalArgumentException("Game not found"));
        if (game.getStatus() != GameStatus.ONGOING) {
            throw new IllegalStateException("Game is not ongoing");
        }
        List<Move> moves = getMoves(gameId);
        int nextNumber = moves.size();
        Move move = Move.builder()
                .gameId(gameId)
                .moveNumber(nextNumber)
                .color(color)
                .x(x)
                .y(y)
                .build();
        return moveRepository.save(move);
    }

    public StoneColor nextColor(UUID gameId) {
        List<Move> moves = getMoves(gameId);
        return moves.size() % 2 == 0 ? StoneColor.B : StoneColor.W;
    }

    public List<List<String>> toKataGoMoves(UUID gameId) {
        List<Move> moves = getMoves(gameId);
        List<List<String>> result = new ArrayList<>();
        for (Move m : moves) {
            String coord = coordToSgf(m.getX(), m.getY());
            result.add(List.of(m.getColor().name(), coord));
        }
        return result;
    }

    private String coordToSgf(int x, int y) {
        char col = (char) ('A' + x);
        if (col >= 'I') col++;
        return "" + col + (y + 1);
    }
}
