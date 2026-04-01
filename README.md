prompt：生成单文件 HTML 塔罗抽卡小游戏（Three.js），集成 MediaPipe Hands（摄像头权限失败自动降级鼠标模式，提供手势 / 鼠标切换按钮）。手势逻辑（除左右移动外）：OPEN 手掌 = 进入待抽牌状态 / 允许抽取；PINCH 捏合 = 射线命中卡牌后抓取并拉到镜头前悬停展示；FIST 握拳 = 确认抽牌并锁定结果；可选 POINT 食指 = 悬停高亮 / 停止惯性。随机逻辑：每次抽取从未抽过牌库随机选 1 张，同时以 Math.random ()<0.5 生成 orientation ∈ {upright,reversed}；若 reversed 则卡牌绕 Z 轴旋转 180° 并显示 “逆位”，并在 UI 展示对应含义文本（正 / 逆两套字段）。卡牌贴图：接入高清 Rider-Waite-Smith 经典塔罗牌图源作为正面图（牌背为统一背面图），支持本地 / URL 两种加载方式与失败占位。灰烬逻辑：确认后将卡牌几何采样为粒子（Points/InstancedBufferGeometry），粒子大小随机、透明度与寿命衰减，上飘 + 轻微湍流噪声，逐帧减少 alpha 并在结束时移除；同时把抽到的牌（含正 / 逆位与牌名）写入历史记录面板并从牌库移除，自动生成下一张待抽卡。
# 🔮 塔罗抽卡小游戏

一个基于 Three.js 的沉浸式塔罗牌抽卡体验，支持手势控制和鼠标操作。

## ✨ 特性

- 🖐️ **手势控制** - 通过 MediaPipe Hands 实现手势识别
- 🖱️ **鼠标模式** - 摄像头不可用时自动降级
- 🎴 **78张完整牌库** - 大阿卡纳 + 小阿卡纳
- 🔄 **正逆位系统** - 随机生成正位或逆位
- 🔥 **灰烬特效** - 确认后卡牌化为粒子飘散
- 📜 **历史记录** - 记录所有抽取结果

## 🚀 快速开始

### 方式一：Docker 启动（推荐）
```bash
docker-compose up --build -d
```
然后访问 `http://localhost:8081`

> 支持 Windows/macOS/Linux，兼容 AMD64 和 ARM64 架构

### 方式二：直接打开
双击 `frontend/index.html` 在浏览器中打开即可。

### 方式三：本地服务器
```bash
# 使用 Python
cd frontend
python -m http.server 8080

# 或使用 Node.js
npx serve frontend
```
然后访问 `http://localhost:8080`

## 🎮 操作说明

### 手势模式
| 手势 | 操作 |
|------|------|
| 🖐️ 张开手掌 | 进入待抽牌状态 |
| 🤏 捏合 | 抓取卡牌 |
| ✊ 握拳 | 确认抽牌 |
| 👆 食指指向 | 悬停高亮 / 停止惯性（可选） |

### 鼠标模式
| 操作 | 效果 |
|------|------|
| 悬停 | 高亮卡牌 |
| 单击 | 抓取卡牌 |
| 双击 | 确认抽牌 |

## 📁 项目结构

```
/
├── frontend/                    # 前端资源目录
│   ├── index.html              # 主应用文件（单文件 HTML，依赖从 CDN 加载）
│   └── images/                 # 图片资源
│       └── tarot/              # 塔罗牌图片 (0.jpg ~ 77.jpg)
├── docs/
│   └── project_design.md       # 项目设计文档
├── docker-compose.yml          # Docker 编排配置
├── Dockerfile                  # Docker 镜像配置
├── .gitignore
└── README.md
```


## 🖼️ 卡牌图片

项目支持本地和 URL 两种图片加载方式，自动回退：

1. **本地图片**（优先）- `frontend/images/tarot/` 目录
2. **在线图源** - Sacred-Texts Rider-Waite-Smith 经典图源
3. **占位图** - 加载失败时自动生成带牌名的占位图

项目已包含 78 张 Rider-Waite-Smith 经典塔罗牌图片，可完全离线使用。

### 自定义图片
如需使用自定义塔罗牌图片，替换 `frontend/images/tarot/` 目录下的文件：

- 正面图片：`0.jpg` ~ `77.jpg`（对应78张牌的ID）
- 背面图片：`back.jpg`（可选）
- 推荐尺寸：300x500 像素

## 🐳 Docker 说明

### 构建并启动
```bash
docker-compose up --build -d
```

### 停止服务
```bash
docker-compose down
```

### 查看日志
```bash
docker-compose logs -f
```

### 多架构支持
镜像基于 `nginx:alpine`，原生支持：
- linux/amd64 (Intel/AMD)
- linux/arm64 (Apple Silicon M1/M2, ARM 服务器)

## 🛠️ 技术栈

- **Three.js 0.160.0** - 3D渲染引擎
- **MediaPipe Hands** - 手势识别
- **Nginx** - 静态资源服务
- **Docker** - 容器化部署

## 📝 许可证

MIT License

---

🌟 享受你的塔罗之旅！
