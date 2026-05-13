# AI 指导棋 (ai-gobang)

AI 指导棋是一款面向围棋爱好者的智能教学应用。核心体验是：**用户与 AI 对弈或自战解说时，获得像人类高段棋手一样的实时指导、赛后复盘和互动问答**。

![AI 指导棋截图](screenshot.png)

## 技术亮点

- **KataGo**（v1.16.4，Metal GPU）提供围棋局面分析、胜率、选点、变化图
- **大模型**（脑池 API）将 KataGo 的数值分析翻译为自然语言教学
- **Flutter** 跨平台客户端（macOS / iOS / Android / Windows）
- **Spring Boot** 服务端，部署在本地 K8s（OrbStack）

## 项目结构

```
ai-gobang/
├── admin/        # 管理后台
├── backend/      # Spring Boot 服务端
├── mobile/       # 移动端
├── docs/         # 设计文档
├── deploy/       # 部署配置
└── start.sh      # 启动脚本
```

> 项目采用 MIT 协议开源，欢迎 Star 和贡献。
