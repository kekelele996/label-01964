# 塔罗抽卡小游戏 - 项目设计文档

## 项目概述

一个基于 Three.js 的塔罗抽卡小游戏，集成 MediaPipe Hands 手势识别，支持摄像头权限失败时自动降级到鼠标模式。采用前端静态资源分离架构，通过 Docker 容器化部署。

## 技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| Three.js | 0.160.0 | 3D渲染引擎 |
| MediaPipe Hands | latest | 手势识别 |
| HTML5/CSS3/ES6+ | - | 前端基础 |
| Nginx | alpine | 静态资源服务 |
| Docker | - | 容器化部署 |

## 核心功能

### 1. 手势控制系统
- **OPEN（张开手掌）**: 进入待抽牌状态
- **PINCH（捏合）**: 抓取卡牌并拉到镜头前
- **FIST（握拳）**: 确认抽牌
- **POINT（食指指向）**: 悬停高亮（可选）

### 2. 鼠标控制（降级模式）
- 鼠标悬停：高亮卡牌
- 单击：抓取卡牌
- 双击：确认抽牌

### 3. 随机抽牌逻辑
- 78张完整塔罗牌库（22张大阿卡纳 + 56张小阿卡纳）
- 50%概率正位/逆位
- 不重复抽取

### 4. 灰烬粒子效果
- 1500个粒子采样
- 向上飘动 + 湍流噪声
- 透明度渐变消失

## 架构设计

```
┌─────────────────────────────────────────────────────────────┐
│                     Frontend Application                     │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐│
│  │                    index.html                            ││
│  │  ┌─────────────┐  ┌─────────────┐                       ││
│  │  │   Styles    │  │   HTML      │                       ││
│  │  │   (CSS)     │  │   Structure │                       ││
│  │  └─────────────┘  └─────────────┘                       ││
│  └─────────────────────────────────────────────────────────┘│
│  ┌─────────────────────────────────────────────────────────┐│
│  │                    js/ (ES Modules)                      ││
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  ││
│  │  │  main.js    │→ │tarot-game.js│→ │  card-3d.js     │  ││
│  │  │  (入口)     │  │ (主控制器)  │  │  (3D卡牌)       │  ││
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  ││
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  ││
│  │  │ config.js   │  │deck-manager │  │particle-system  │  ││
│  │  │ (配置)      │  │ (牌库管理)  │  │ (粒子效果)      │  ││
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  ││
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  ││
│  │  │gesture-     │  │mouse-       │  │  ui-manager.js  │  ││
│  │  │recognizer.js│  │controller.js│  │  (UI管理)       │  ││
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  ││
│  └─────────────────────────────────────────────────────────┘│
│  ┌─────────────────────────────────────────────────────────┐│
│  │                    js/ (外部依赖)                        ││
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  ││
│  │  │ three.min.js│  │  hands.js   │  │ camera_utils.js │  ││
│  │  │ (3D渲染)    │  │ (手势识别)  │  │ (摄像头工具)    │  ││
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  ││
│  └─────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Docker Container                          │
│  ┌─────────────────────────────────────────────────────────┐│
│  │                    Nginx Server                          ││
│  │                    Port: 8081                            ││
│  └─────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

## 状态机

```
IDLE → READY → GRABBING → CONFIRMING → DISSOLVING → IDLE
```

## 模块设计

### 核心类（ES Modules）

| 类名 | 职责 | 文件位置 |
|------|------|----------|
| `TarotGame` | 主游戏控制器，管理状态和流程 | js/tarot-game.js |
| `DeckManager` | 牌库管理，抽牌逻辑 | js/deck-manager.js |
| `Card3D` | 3D卡牌对象，贴图和动画 | js/card-3d.js |
| `GestureRecognizer` | 手势识别封装 | js/gesture-recognizer.js |
| `MouseController` | 鼠标输入处理 | js/mouse-controller.js |
| `AshParticleSystem` | 灰烬粒子效果 | js/particle-system.js |
| `UIManager` | UI状态管理 | js/ui-manager.js |
| `ErrorHandler` | 错误处理和兼容性检查 | js/error-handler.js |

### 配置和数据模块

| 模块 | 职责 | 文件位置 |
|------|------|----------|
| `config` | 游戏配置常量和枚举 | js/config.js |
| `utils` | 工具函数（插值、缓动、噪声） | js/utils.js |
| `tarot-data` | 78张塔罗牌数据定义 | js/tarot-data.js |
| `main` | 应用入口，初始化逻辑 | js/main.js |

### 外部依赖

| 库名 | 版本 | 用途 | 文件 |
|------|------|------|------|
| Three.js | 0.160.0 | WebGL 3D渲染 | js/three.min.js |
| MediaPipe Hands | latest | 手势识别模型 | js/hands.js |
| Camera Utils | latest | 摄像头处理 | js/camera_utils.js |

## 文件结构

```
/
├── frontend/                    # 前端资源目录
│   ├── index.html              # 主HTML文件（仅包含结构和样式）
│   └── js/                     # JavaScript 模块
│       ├── main.js             # 入口模块
│       ├── config.js           # 配置常量和枚举
│       ├── utils.js            # 工具函数
│       ├── tarot-data.js       # 78张塔罗牌数据
│       ├── deck-manager.js     # 牌库管理器
│       ├── gesture-recognizer.js # 手势识别器
│       ├── mouse-controller.js # 鼠标控制器
│       ├── card-3d.js          # 3D卡牌类
│       ├── particle-system.js  # 灰烬粒子系统
│       ├── ui-manager.js       # UI管理器
│       ├── error-handler.js    # 错误处理工具
│       ├── tarot-game.js       # 游戏主控制器
│       ├── three.min.js        # Three.js 3D引擎
│       ├── hands.js            # MediaPipe 手势识别
│       └── camera_utils.js     # MediaPipe 摄像头工具
├── docs/
│   └── project_design.md       # 项目设计文档
├── .kiro/
│   └── specs/                  # 规格说明文档
├── docker-compose.yml          # Docker 编排配置
├── Dockerfile                  # Docker 镜像配置
├── .gitignore                  # Git 忽略配置
└── README.md                   # 项目说明
```

## 部署架构

### Docker 部署
- 基础镜像: `nginx:alpine`
- 支持架构: AMD64 / ARM64
- 暴露端口: 8081
- 启动命令: `docker-compose up --build -d`

### 本地开发
- 直接打开 `frontend/index.html`
- 或使用本地服务器: `cd frontend && python -m http.server 8080`

## 性能优化

1. **粒子系统**: 使用 BufferGeometry + ShaderMaterial
2. **贴图**: Canvas 生成占位图，避免网络加载阻塞
3. **渲染**: 限制像素比为2，减少高分屏开销
4. **手势识别**: 5秒超时保护，自动降级鼠标模式

## 浏览器兼容性

- Chrome 80+
- Firefox 75+
- Safari 13+
- Edge 80+

需要支持：
- WebGL 2.0
- getUserMedia API（手势模式）
