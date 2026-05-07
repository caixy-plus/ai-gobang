# AI 指导棋 — 设计文档

> 日期：2026-05-06
> 范围：围棋（19×19）AI 指导棋，Flutter 跨平台客户端 + Spring Boot 服务端
> 部署：本地 K8s（OrbStack）+ 宿主机 KataGo（Metal GPU）

---

## 1. 项目概述

AI 指导棋是一款面向围棋爱好者的智能教学应用。核心体验是：**用户与 AI 对弈或自战解说时，获得像人类高段棋手一样的实时指导、赛后复盘和互动问答**。

技术亮点：
- KataGo（v1.16.4，Metal GPU）提供围棋局面分析、胜率、选点、变化图
- 大模型（脑池 API）将 KataGo 的数值分析翻译为自然语言教学
- Flutter 跨平台客户端（macOS / iOS / Android / Windows）
- 服务端 Spring Boot 部署在本地 K8s（OrbStack）

---

## 2. 范围与边界

### 2.1 包含（In Scope）

| 阶段 | 功能 |
|---|---|
| Phase 1（MVP） | 人机对弈（KataGo 执黑/白）、基础棋盘 UI、落子同步、SGF 导入导出 |
| Phase 2（实时指导） | 对弈中 AI 提示（胜率条、推荐选点、简短评语）、用户主动请求提示 |
| Phase 3（复盘+对话） | 赛后胜率曲线、关键失误/好手标注、自然语言复盘报告、对话式问答（"这步为什么不行"） |
| Phase 4（课程） | 死活题/定式题库、AI 出题、作答点评、进度追踪 |

### 2.2 不包含（Out of Scope）

- 在线人人对弈（PVP）—— 第一版只做 PVC（人机）
- 五子棋或其他棋类
- 付费订阅/会员体系
- 多语言（第一版仅中文）
- 云服务部署（仅限本地 K8s）

---

## 3. 架构总览

```
┌─────────────────────────────────────────────────────────────────────────┐
│                              客户端 (Flutter)                            │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐ │
│  │  GameBoard  │  │  Analysis   │  │   ChatPanel │  │   CoursePage    │ │
│  │  (19×19)    │  │  (胜率/选点) │  │  (对话教学)  │  │  (死活/定式)    │ │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └─────────────────┘ │
│         └────────────────┴────────────────┘                              │
│                          WebSocket / HTTP                                │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                           本地 K8s 集群 (OrbStack)                       │
│                                                                         │
│  ┌─────────────────────────────────────────────────────────────┐       │
│  │              ai-gobang-server (Spring Boot)                  │       │
│  │  ┌─────────┐  ┌─────────┐  ┌─────────────┐  ┌───────────┐  │       │
│  │  │  Auth   │  │  Game   │  │ AI-Analysis │  │ Teaching  │  │       │
│  │  │  (JWT)  │  │ (对局/SGF)│  │ (KataGo桥接)│  │(大模型编排)│  │       │
│  │  └─────────┘  └─────────┘  └──────┬──────┘  └─────┬─────┘  │       │
│  └───────────────────────────────────┼───────────────┼────────┘       │
│                                      │               │                │
│  ┌───────────────────────────────────┘               │                │
│  │              PostgreSQL (棋谱/用户对局)             │                │
│  │              Redis (WebSocket会话/热点局面缓存)      │                │
│  └────────────────────────────────────────────────────┘                │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼  HTTP (host.orb.internal:8081)
┌─────────────────────────────────────────────────────────────────────────┐
│                         KataGo Gateway (宿主机)                          │
│                    Python FastAPI → katago analysis                      │
│                          localhost:8081                                  │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼  Process spawn
┌─────────────────────────────────────────────────────────────────────────┐
│                         KataGo v1.16.4 (宿主机)                          │
│                    /opt/homebrew/bin/katago analysis                     │
│                         Metal Backend (M3 Max GPU)                       │
└─────────────────────────────────────────────────────────────────────────┘
```

### 3.1 架构决策记录

| 决策 | 选择 | 理由 |
|---|---|---|
| KataGo 部署位置 | 宿主机守护进程 | Apple Silicon K8s 容器无法访问 Metal GPU，必须宿主机运行 |
| KataGo 封装方式 | Python FastAPI Gateway | `analysis` 子命令支持 JSON 流，比 GTP 更适合服务化；Gateway 负责队列、缓存、超时 |
| 通信协议 | WebSocket (STOMP) + REST | 落子实时同步用 WS，分析/复盘用 HTTP |
| 客户端状态 | Riverpod | Flutter 官方推荐，适合棋盘+分析+聊天的复杂全局状态 |
| 棋盘渲染 | CustomPainter | 自绘 19×19，支持坐标、手数、选点热图、变化图，性能优于 WebView |

---

## 4. 技术栈

| 层级 | 技术 | 版本/说明 |
|---|---|---|
| 客户端框架 | Flutter | 3.x，Dart 3 |
| 客户端状态 | flutter_riverpod | 全局状态管理 |
| 客户端网络 | dio + web_socket_channel | HTTP + WebSocket |
| 客户端图表 | fl_chart | 胜率曲线 |
| 服务端框架 | Spring Boot | 3.2 + Java 21 |
| 服务端 ORM | Spring Data JPA | PostgreSQL |
| 服务端缓存 | Spring Data Redis | Lettuce |
| 服务端 WS | Spring WebSocket (STOMP) | SockJS fallback |
| 数据库 | PostgreSQL | 15 |
| 缓存 | Redis | 7 |
| AI 网关 | Python + FastAPI | Uvicorn ASGI |
| AI 引擎 | KataGo | v1.16.4，analysis 子命令 |
| 大模型 | 脑池 API | 通过 app_plat `/v1/brain/chat/completions` |
| K8s 平台 | OrbStack | 本地单节点 |

---

## 5. 服务端设计

### 5.1 模块划分

```
ai-gobang-server/
├── auth/              # JWT + OAuth（复用 brain-think 链路）
├── game/              # 对局生命周期、落子、计时、SGF
├── ai/                # KataGo HTTP 客户端、分析服务、缓存
├── teaching/          # 大模型编排、提示词、复盘报告
├── course/            # 题库、作答、进度
├── ws/                # WebSocket/STOMP 对局同步
└── common/            # 异常处理、AOP、配置
```

### 5.2 核心 API

#### 认证
```
POST /api/auth/exchange        # OAuth code 换 btJwt
POST /api/auth/refresh         # 刷新 token
GET  /api/auth/me              # 当前用户
```

#### 对局
```
POST /api/games                # 创建对局 { boardSize: 19, komi: 7.5, aiLevel: "hard" }
GET  /api/games/{id}           # 获取对局状态（含手顺）
POST /api/games/{id}/moves     # 落子 { x, y, color } → 广播 WS
POST /api/games/{id}/resign    # 认输
POST /api/games/{id}/pass      # 停一手
GET  /api/games/{id}/sgf       # 导出 SGF
POST /api/games/{id}/sgf       # 导入 SGF 并创建对局
```

#### AI 分析
```
POST /api/analyze/position     # 分析当前局面
  Body: { gameId, moves[], rules, komi }
  Resp: { winrate, scoreLead, bestMoves[], pv[][] }

POST /api/analyze/game         # 整盘复盘分析
  Body: { gameId }
  Resp: { winrateCurve[], keyMoves[], summary }
```

#### 教学
```
POST /api/teaching/hint        # 请求当前局面提示
  Resp: { suggestedMove, winrate, comment: "AI推荐下在Q4，扩展右边势力" }

POST /api/teaching/review      # 生成复盘报告
  Body: { gameId }
  Resp: { report: "markdown 格式完整报告" }

POST /api/teaching/chat        # 对话式问答
  Body: { gameId, message: "这步为什么不好" }
  Resp: { reply: "自然语言回答", relatedMove?: {x,y} }
```

#### 题库
```
GET  /api/courses              # 题库列表（标签过滤：死活/定式/手筋）
GET  /api/courses/{id}         # 题目详情（题面 SGF）
POST /api/courses/{id}/submit  # 提交作答 { moves[] }
GET  /api/courses/progress     # 学习进度
```

### 5.3 KataGo 桥接设计

#### 为什么用 `analysis` 子命令而非 `gtp`？

| 特性 | gtp | analysis |
|---|---|---|
| 输入格式 | 纯文本命令 | JSON Lines |
| 并发性 | 单线程阻塞 | 支持多位置并行分析 |
| 输出 | 文本需解析 | 结构化 JSON |
| 状态 | 有状态（需维护棋盘） | 无状态（每请求含完整手顺） |
| 服务化难度 | 高 | 低 |

#### Gateway 职责（Python FastAPI）

```python
# 核心端点
POST /analyze        → 调用 katago analysis，返回分析结果
POST /genmove        → 调用 katago gtp genmove（用于 AI 落子）
GET  /health         → KataGo 进程健康检查
```

**Gateway 额外功能**：
- **请求队列**：KataGo analysis 单进程内是串行的，Gateway 维护队列 + 超时（默认 30s）
- **LRU 缓存**：相同局面（相同 moves + rules）缓存 1 小时，减少重复计算
- **模型管理**：支持通过 API 切换 KataGo 网络模型（如 10b / 20b）
- **进程守护**：KataGo 崩溃时自动重启

#### KataGo analysis 请求/响应示例

```json
// 请求
{
  "id": "game-001-move-12",
  "moves": [["B","R16"],["W","D4"],["B","Q3"]],
  "rules": "chinese",
  "komi": 7.5,
  "boardXSize": 19,
  "boardYSize": 19,
  "analyzeTurns": [3],
  "maxVisits": 500
}

// 响应
{
  "id": "game-001-move-12",
  "moveInfos": [
    {
      "move": "Q4",
      "visits": 1204,
      "winrate": 0.4521,
      "scoreLead": -0.8,
      "pv": ["Q4","R14","Q16","P15"]
    },
    {
      "move": "C16",
      "visits": 892,
      "winrate": 0.4489,
      "scoreLead": -1.1,
      "pv": ["C16","D16","C15"]
    }
  ],
  "rootInfo": {
    "winrate": 0.4521,
    "scoreLead": -0.8
  }
}
```

### 5.4 WebSocket 设计（STOMP）

```
连接: ws://ai-gobang-server/ws/gs-guide
订阅: /topic/game/{gameId}          # 接收对局事件
发送: /app/game/{gameId}/move       # 发送落子
发送: /app/game/{gameId}/request-ai  # 请求 AI 落子
```

**消息类型**：
```java
enum GameMessageType {
    MOVE,           // 玩家落子
    AI_MOVE,        // AI 落子
    PASS,           // 停一手
    RESIGN,         // 认输
    ANALYSIS,       // AI 分析结果（胜率、选点）
    CHAT,           // 教学对话消息
    GAME_OVER       // 对局结束（含结果）
}
```

---

## 6. 客户端设计

### 6.1 页面结构

```
App
├── LoginPage              # OAuth WebView（复用 brain-think 模式）
├── HomePage
│   ├── 开始对弈 → GamePage
│   ├── 复盘历史 → ReviewPage
│   ├── 题库练习 → CoursePage
│   └── 设置
├── GamePage（核心）
│   ├── BoardArea          # 棋盘区域（CustomPainter）
│   ├── AnalysisPanel      # 侧边栏/底部面板
│   │   ├── WinrateBar     # 胜率条（黑 50% 白）
│   │   ├── MoveHeatmap    # 选点热图列表
│   │   └── AiComment      # AI 一句话评语
│   ├── ChatOverlay        # 悬浮对话按钮 → 展开面板
│   └── ControlBar         # 工具栏
│       ├── 悔棋
│       ├── 停一手
│       ├── 认输
│       ├── 请求提示
│       └── 分析开关
├── ReviewPage
│   ├── WinrateChart       # fl_chart 胜率曲线
│   ├── KeyMovesList       # 关键手列表
│   └── AiReport           # AI 复盘报告（Markdown 渲染）
├── CoursePage
│   ├── ProblemBoard       # 题面棋盘（局部显示）
│   ├── AnswerInput        # 落子作答
│   └── ResultPanel        # 正解/错解 + AI 点评
└── HistoryPage            # 对局历史列表（SGF 缩略图）
```

### 6.2 棋盘组件（BoardPainter）

**CustomPainter 绘制层级**：
1. 背景（木质纹理 / 纯色）
2. 网格线（19×19）
3. 星位（9 个黑点）
4. 坐标标记（A-T，1-19）
5. 棋子（黑/白，带阴影）
6. 最后手标记（红方块）
7. AI 选点热图（半透明圆圈，颜色表示胜率高低）
8. 变化图虚线（如果用户查看某 AI 推荐的变化）
9. 手数数字（小字号，棋子中心）

**交互**：
- 单指点击/触摸：落子（需二次确认或预览）
- 双指缩放：棋盘缩放
- 单指拖动：缩放后平移
- 长按：显示该点坐标和当前 AI 评估

### 6.3 状态管理（Riverpod）

```dart
// 核心 Provider
final gameStateProvider = StateNotifierProvider<GameStateNotifier, GameState>(...);
final analysisProvider = StateNotifierProvider<AnalysisNotifier, AnalysisState>(...);
final chatProvider = StateNotifierProvider<ChatNotifier, List<ChatMessage>>(...);
final wsProvider = Provider<WebSocketService>(...);

// GameState
class GameState {
  final List<List<Stone?>> board;      // 19×19，null=空
  final List<Move> moveHistory;
  final StoneColor currentPlayer;
  final GameStatus status;
  final DateTime? lastMoveTime;
}

// AnalysisState
class AnalysisState {
  final bool isAnalyzing;
  final double? winrate;               // 0.0 ~ 1.0（黑方视角）
  final double? scoreLead;
  final List<CandidateMove> bestMoves; // TOP-5 选点
  final String? comment;
}
```

---

## 7. 数据模型

### 7.1 ER 图（核心实体）

```
User ──< Game >── Move
                │
                ├──< AnalysisResult
                │
                └──< ChatMessage

Course >── CourseProblem >── UserProgress
```

### 7.2 核心表结构

#### `users`（复用 brain-think/app_plat 用户体系，可选本地扩展）
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY,
    platform_user_id VARCHAR(64) UNIQUE,  -- app_plat 用户 ID
    nickname VARCHAR(32),
    rank VARCHAR(8),                      -- 业余段位，如 "3d"
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### `games`
```sql
CREATE TABLE games (
    id UUID PRIMARY KEY,
    user_id UUID REFERENCES users(id),
    black_player VARCHAR(32),             -- "human" 或 "katago"
    white_player VARCHAR(32),
    board_size INT DEFAULT 19,
    rules VARCHAR(16) DEFAULT 'chinese',
    komi DECIMAL(3,1) DEFAULT 7.5,
    status VARCHAR(16) DEFAULT 'ongoing', -- ongoing, paused, finished
    result VARCHAR(16),                   -- B+R, W+2.5, draw, etc.
    sgf TEXT,                             -- 完整 SGF
    created_at TIMESTAMPTZ DEFAULT NOW(),
    ended_at TIMESTAMPTZ
);
```

#### `moves`
```sql
CREATE TABLE moves (
    id UUID PRIMARY KEY,
    game_id UUID REFERENCES games(id),
    move_number INT NOT NULL,
    color CHAR(1) NOT NULL,               -- B or W
    x INT NOT NULL,                       -- 0-18
    y INT NOT NULL,                       -- 0-18
    timestamp TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(game_id, move_number)
);
```

#### `analysis_results`
```sql
CREATE TABLE analysis_results (
    id UUID PRIMARY KEY,
    game_id UUID REFERENCES games(id),
    move_number INT NOT NULL,
    winrate DECIMAL(5,4),                 -- 黑方胜率
    score_lead DECIMAL(5,2),
    best_move VARCHAR(4),                 -- 如 "Q4"
    best_move_winrate DECIMAL(5,4),
    pv TEXT,                              -- 变化图主选，JSON 数组
    is_key_move BOOLEAN DEFAULT FALSE,    -- 是否关键手
    key_move_type VARCHAR(16),            -- mistake, good, brilliant
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(game_id, move_number)
);
```

#### `chat_messages`
```sql
CREATE TABLE chat_messages (
    id UUID PRIMARY KEY,
    game_id UUID REFERENCES games(id),
    role VARCHAR(16) NOT NULL,            -- user, assistant, system
    content TEXT NOT NULL,
    related_move_number INT,              -- 关联手数（可选）
    created_at TIMESTAMPTZ DEFAULT NOW()
);
```

#### `course_problems`
```sql
CREATE TABLE course_problems (
    id UUID PRIMARY KEY,
    title VARCHAR(128),
    type VARCHAR(16),                     -- life_death, joseki, tesuji
    difficulty VARCHAR(8),                -- beginner, intermediate, advanced
    sgf TEXT NOT NULL,                    -- 题面 SGF（含正解分支）
    answer_moves JSONB,                   -- 正解手顺
    explanation TEXT,                     -- 讲解
    tags TEXT[]                           -- 标签数组
);
```

---

## 8. AI 编排设计

### 8.1 实时指导流程

```
用户落子 ──▶ 服务端收到 MOVE
              │
              ├──▶ 持久化 move 到 DB
              ├──▶ WS 广播给所有订阅者
              └──▶ 异步触发分析（如果用户开启"自动分析"）
                     │
                     ▼
              KataGo Gateway /analyze
                     │
                     ▼
              返回 { winrate, bestMoves[] }
                     │
                     ▼
              缓存到 Redis（TTL 1h）
                     │
                     ▼
              组装 WS ANALYSIS 消息推送客户端
                     │
                     ▼
              客户端：更新胜率条、显示选点热图
```

### 8.2 复盘报告生成流程

```
用户请求复盘 ──▶ 服务端获取完整 moves
                    │
                    ├──▶ 批量调用 KataGo /analyze（每手）
                    │      生成 winrateCurve[]
                    │
                    ├──▶ 计算胜率波动 > 10% 的关键手
                    │      标记为 mistake / good / brilliant
                    │
                    └──▶ 调用大模型生成自然语言报告
                           │
                           Prompt:
                           "你是一位围棋高段教练。以下是整盘棋的 AI 分析数据：
                           - 黑方胜率变化：[0.50, 0.52, 0.48, ...]
                           - 关键失误：第 32 手（黑），胜率下降 18%
                           - AI 推荐变化图：...
                           请写一段 300 字左右的复盘总结，指出主要问题
                           和 2-3 个改进建议。"
                           │
                           ▼
                    返回 Markdown 格式报告
```

### 8.3 对话式问答流程

```
用户提问："这步为什么不好"
    │
    ▼
服务端组装上下文：
  - 当前局面手顺
  - 该手的 AI 分析数据（胜率下降、AI 推荐选点）
  - 之前 3 轮对话历史（来自 chat_messages 表）
    │
    ▼
调用大模型（流式返回）
    │
    ▼
返回自然语言回答，可选附带 relatedMove
```

### 8.4 提示词模板

#### 系统提示词（System Prompt）

```
你是一位资深的围棋教练，拥有职业棋手水平。你的任务是用通俗易懂的中文，
将 AI（KataGo）的局面分析数据转化为对人类棋友有用的教学建议。

规则：
1. 语言要口语化、亲切，避免过多术语堆砌
2. 每次回答控制在 100 字以内，除非用户明确要求详细解释
3. 提到具体选点时，使用棋盘坐标（如 Q4、D16）
4. 不仅要指出问题，还要给出改进方向
5. 根据用户段位调整深度：面对低段棋友多讲基础棋理，面对高段讲微妙得失
```

#### 实时指导提示词

```
当前局面：黑方胜率 {winrate}%，目差 {scoreLead} 目。
AI 推荐 TOP3：{bestMoves}。
用户刚刚下了 {userMove}，AI 认为这一步导致胜率下降 {drop}%。

请用一句话点评用户这步棋，并给出改进建议。
```

---

## 9. K8s 部署清单

### 9.1 Namespace

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: ai-gobang
```

### 9.2 PostgreSQL

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
  namespace: ai-gobang
spec:
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
        - name: postgres
          image: postgres:15-alpine
          env:
            - name: POSTGRES_DB
              value: aigobang
            - name: POSTGRES_USER
              value: aigobang
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: db-secret
                  key: password
          ports:
            - containerPort: 5432
          volumeMounts:
            - name: pgdata
              mountPath: /var/lib/postgresql/data
      volumes:
        - name: pgdata
          persistentVolumeClaim:
            claimName: postgres-pvc
---
apiVersion: v1
kind: Service
metadata:
  name: postgres
  namespace: ai-gobang
spec:
  selector:
    app: postgres
  ports:
    - port: 5432
```

### 9.3 Redis

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
  namespace: ai-gobang
spec:
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
        - name: redis
          image: redis:7-alpine
          ports:
            - containerPort: 6379
---
apiVersion: v1
kind: Service
metadata:
  name: redis
  namespace: ai-gobang
spec:
  selector:
    app: redis
  ports:
    - port: 6379
```

### 9.4 Spring Boot Server

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ai-gobang-server
  namespace: ai-gobang
spec:
  replicas: 1
  selector:
    matchLabels:
      app: ai-gobang-server
  template:
    metadata:
      labels:
        app: ai-gobang-server
    spec:
      containers:
        - name: server
          image: ai-gobang-server:latest
          imagePullPolicy: Never
          ports:
            - containerPort: 8080
          env:
            - name: SPRING_DATASOURCE_URL
              value: jdbc:postgresql://postgres:5432/aigobang
            - name: SPRING_REDIS_HOST
              value: redis
            - name: KATAGO_GATEWAY_URL
              value: http://host.orb.internal:8081  # OrbStack 宿主机地址
            - name: PLATFORM_BRAIN_API_KEY
              valueFrom:
                secretKeyRef:
                  name: brain-secret
                  key: api-key
```

### 9.5 KataGo Gateway（宿主机，非 K8s）

宿主机直接运行：

```bash
# 1. 创建 Python 虚拟环境
python3 -m venv ~/katago-gateway
source ~/katago-gateway/bin/activate
pip install fastapi uvicorn httpx

# 2. 启动 Gateway（监听所有接口，供 k8s 访问）
uvicorn gateway:app --host 0.0.0.0 --port 8081

# 3. 确保 KataGo 模型和配置已就绪
# ~/.katago/default_gtp.cfg
# ~/.katago/default_model.bin.gz
```

> OrbStack 中 k8s Pod 访问宿主机使用 `host.orb.internal`（OrbStack 特有 DNS），而非 `host.docker.internal`。

---

## 10. 关键交互流程

### 10.1 创建对局并开始人机对战

```
用户点击"开始对弈" ──▶ Flutter POST /api/games
                          { blackPlayer: "human", whitePlayer: "katago", ... }
                          │
                          ▼
                    服务端创建 Game 记录，返回 gameId
                          │
                          ▼
                    Flutter 跳转 GamePage，连接 WS /topic/game/{id}
                          │
                    用户落子（黑先）──▶ WS /app/game/{id}/move
                          │
                          ▼
                    服务端：
                      1. 校验落子合法性
                      2. 写入 moves 表
                      3. WS 广播 MOVE 事件
                      4. 如果下一个是 AI ──▶ 调用 KataGo /genmove
                          │
                          ▼
                    AI 返回坐标 ──▶ 服务端写入 moves 表
                          │
                          ▼
                    WS 广播 AI_MOVE 事件
                          │
                          ▼
                    客户端更新棋盘，显示 AI 落子
```

### 10.2 用户请求提示

```
用户点击"请求提示" ──▶ Flutter POST /api/teaching/hint
                             { gameId }
                             │
                             ▼
                        服务端：
                          1. 获取当前局面 moves
                          2. 调 KataGo /analyze 得最佳选点
                          3. 组装提示词调大模型
                          4. 返回 { suggestedMove, comment }
                             │
                             ▼
                        客户端：
                          1. 在棋盘闪烁 suggestedMove
                          2. 在 AnalysisPanel 显示 comment
```

---

## 11. 安全与性能

### 11.1 安全

| 风险 | 措施 |
|---|---|
| KataGo Gateway 暴露在局域网 | 仅监听 localhost，或通过防火墙限制 k8s 网段 |
| API 滥用（大量分析请求） | 用户级限流：10 次/分钟（分析），100 次/小时 |
| WebSocket 未认证连接 | 连接时校验 JWT，拒绝非法订阅 |
| SGF 文件上传 | 限制大小（< 1MB），禁止解析外部实体（XXE 防护） |
| 大模型 API Key 泄露 | 仅服务端持有，不走客户端 |

### 11.2 性能

| 瓶颈 | 策略 |
|---|---|
| KataGo 分析延迟（~1-3s/局面） | Redis LRU 缓存相同局面；批量复盘时后台队列处理 |
| 大模型流式响应慢 | 客户端显示 loading；关键分析数据先展示，评语流式追加 |
| 19×19 棋盘渲染 | CustomPainter 只重绘变化区域；棋子用 `RepaintBoundary` |
| WebSocket 并发 | 单节点 OrbStack 支撑；后续可扩展为 Redis Pub/Sub 多实例 |

---

## 12. 目录结构（预期）

```
ai-gobang/
├── client/                          # Flutter 客户端
│   ├── lib/
│   │   ├── main.dart
│   │   ├── config.dart              # API 基地址（仅 Spring Boot Server）
│   │   ├── providers/               # Riverpod Providers
│   │   ├── pages/                   # 页面
│   │   ├── widgets/                 # 组件（BoardPainter, AnalysisPanel...）
│   │   ├── models/                  # 数据类
│   │   ├── services/                # API 服务、WebSocket 服务
│   │   └── utils/                   # SGF 解析、坐标转换
│   ├── pubspec.yaml
│   └── ...
│
├── server/                          # Spring Boot 服务端
│   ├── src/main/java/com/aigobang/
│   │   ├── auth/
│   │   ├── game/
│   │   ├── ai/
│   │   ├── teaching/
│   │   ├── course/
│   │   ├── ws/
│   │   └── config/
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── db/migration/            # Flyway 迁移脚本
│   ├── pom.xml
│   └── Dockerfile
│
├── katago-gateway/                  # Python FastAPI KataGo 桥接
│   ├── gateway.py
│   ├── katago_client.py             # 封装 analysis / gtp 调用
│   ├── cache.py                     # LRU 缓存
│   ├── requirements.txt
│   └── Dockerfile
│
├── k8s/                             # K8s 部署清单
│   ├── namespace.yaml
│   ├── postgres.yaml
│   ├── redis.yaml
│   ├── server-deployment.yaml
│   └── ingress.yaml                 # 可选
│
└── docs/design/
    └── 2026-05-06-ai-gobang-design.md   # 本文件
```

---

## 13. 附录：KataGo 本地配置检查清单

```bash
# 1. 确认 KataGo 版本和后端
katago version
# 期望：KataGo v1.16.4, Using Metal backend

# 2. 生成默认配置（如果还没有）
mkdir -p ~/.katago
katago genconfig -model ~/.katago/default_model.bin.gz -output ~/.katago/default_gtp.cfg

# 3. 下载网络模型（如未下载）
# 推荐 20b 模型（平衡性能和棋力）
curl -L -o ~/.katago/default_model.bin.gz \
  https://media.katagotraining.org/uploaded/networks/models/kata1/kata1-b20c256x2-s5303129600-d1228401921.bin.gz

# 4. 测试 analysis 子命令
echo '{"id":"test","moves":[],"rules":"chinese","komi":7.5,"boardXSize":19,"boardYSize":19,"analyzeTurns":[0]}' | \
  katago analysis -config ~/.katago/default_gtp.cfg -model ~/.katago/default_model.bin.gz

# 5. 测试 benchmark（评估本地性能）
katago benchmark -config ~/.katago/default_gtp.cfg -model ~/.katago/default_model.bin.gz
```

---

## 14. 修订记录

| 日期 | 版本 | 变更 |
|---|---|---|
| 2026-05-06 | v1.0 | 初版设计文档 |
