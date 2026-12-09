# 喵喵过街 (Kitties Crossing)

> 帮一只圆滚滚的小猫，走过一条长得离谱的斑马线。

2D 竖屏休闲跑酷，Godot 4.7.2 开发，目标平台为手机（竖屏）与 PC（竖窗口）。

## 当前状态

- 阶段：**P2 垂直切片**（P2-01/04/05/06 已完成）
- 下一步：**P2-02 慢蜗牛 / P1-10 试玩**
- 引擎：Godot 4.7.2（GL Compatibility）

## 技术栈

| 项 | 内容 |
|---|---|
| 引擎 | Godot 4.7.2 stable |
| 脚本 | GDScript |
| 设计分辨率 | 1080 × 1920（9:16 竖屏） |
| 渲染 | GL Compatibility（兼容中低端手机） |
| 物理帧率 | 60 Hz |

## 目录结构

```
.
├── project.godot          # 工程配置
├── data/
│   └── config.json        # 玩法数值配置表
├── scenes/
│   ├── main.tscn          # 主场景
│   └── player.tscn        # 小猫（含碰撞盒）
├── scripts/
│   ├── main.gd            # 主场景脚本
│   ├── autoload/
│   │   ├── config.gd      # 全局配置加载器
│   │   ├── input_router.gd # 输入抽象（鼠标/触摸/键盘）
│   │   └── game_state.gd  # 滚动速度与距离
│   ├── player/
│   │   └── player.gd      # 小猫移动（占位绘制）
│   ├── obstacles/
│   │   ├── car.gd         # 发条小汽车（占位绘制）
│   │   └── chestnut.gd    # 滚栗子（占位绘制）
│   ├── ui/
│   │   └── hud.gd         # 距离 HUD
│   └── world/
│       ├── crosswalk.gd   # 斑马线滚动
│       ├── game_camera.gd # 相机与震屏
│       └── obstacle_spawner.gd # 对象池 + 波次导演
├── docs/
│   ├── 一线-游戏策划案.md
│   ├── 一线-项目执行清单.md
│   └── 游戏创意-一线与回声.md
└── .tools/                # 本地 Godot（不入库）
```

## 运行

### 用编辑器

1. 安装 Godot 4.7.2（或用本仓库 `.tools/Godot.app`）。
2. 打开 Godot，导入本目录下的 `project.godot`。
3. 按 F5 运行。

### 命令行（headless 验证）

```bash
./.tools/Godot.app/Contents/MacOS/Godot --headless --path . --quit-after 3
```

## 文档

- [游戏策划案](docs/一线-游戏策划案.md)
- [项目执行清单](docs/一线-项目执行清单.md)
- [创意记录（含《回声》）](docs/游戏创意-一线与回声.md)

## 里程碑

P0 初始化 → P1 灰盒 → P2 垂直切片 → P3 MVP → P4 打磨 → P5 测试 → P6 发布

## 许可

Private / All rights reserved.
