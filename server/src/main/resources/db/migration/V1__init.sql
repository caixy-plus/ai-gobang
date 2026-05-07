CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE games (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    black_player VARCHAR(32) NOT NULL,
    white_player VARCHAR(32) NOT NULL,
    board_size INT NOT NULL DEFAULT 19,
    rules VARCHAR(16) NOT NULL DEFAULT 'chinese',
    komi DECIMAL(3,1) NOT NULL DEFAULT 7.5,
    status VARCHAR(16) NOT NULL DEFAULT 'ongoing',
    result VARCHAR(16),
    sgf TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at TIMESTAMPTZ
);

CREATE TABLE moves (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    game_id UUID NOT NULL REFERENCES games(id) ON DELETE CASCADE,
    move_number INT NOT NULL,
    color CHAR(1) NOT NULL,
    x INT NOT NULL,
    y INT NOT NULL,
    timestamp TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(game_id, move_number)
);
