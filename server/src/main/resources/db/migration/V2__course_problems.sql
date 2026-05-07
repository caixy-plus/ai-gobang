CREATE TABLE course_problems (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(128) NOT NULL,
    type VARCHAR(16) NOT NULL,          -- life_death, joseki, tesuji
    difficulty VARCHAR(8) NOT NULL,     -- beginner, intermediate, advanced
    sgf TEXT NOT NULL,                  -- 题面 SGF（完整或局部）
    answer_moves JSONB NOT NULL,        -- 正解手顺，如 [["B",3,3],["W",3,4],...]
    explanation TEXT,                   -- 讲解文字
    tags TEXT[]                         -- 标签数组
);

-- 插入示例题目：基础死活题（黑先活）
INSERT INTO course_problems (title, type, difficulty, sgf, answer_moves, explanation, tags)
VALUES (
    '黑先做活',
    'life_death',
    'beginner',
    '(;GM[1]FF[4]SZ[19];B[qd];W[dd])',
    '[["B", 3, 3], ["W", 3, 4], ["B", 4, 3]]',
    '黑棋在角部需要先抢占要点，形成两眼即可做活。',
    ARRAY['角部', '做眼']
);

INSERT INTO course_problems (title, type, difficulty, sgf, answer_moves, explanation, tags)
VALUES (
    '黑先断吃',
    'tesuji',
    'beginner',
    '(;GM[1]FF[4]SZ[19];B[pd];W[pq])',
    '[["B", 15, 3], ["W", 15, 4], ["B", 16, 3]]',
    '利用对方气紧的弱点，断打后形成分断。',
    ARRAY['手筋', '分断']
);
