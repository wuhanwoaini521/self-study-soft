# self-study-soft

一个基于 Flutter 的个人管理工具原型，当前聚焦三个离线模块：

- Knowledge Base: Markdown 知识笔记入口
- Calendar: 个人日程与提醒入口
- Travel Planner: 行程与资料规划入口

## 当前完成

- 初始化 Flutter 跨平台工程
- 落地首页总览和 3 个功能模块原型页
- 建立基础目录结构：`app / core / shared / features`
- 补充基础 Widget 测试

## 目录说明

- `lib/app`: 应用入口与主题
- `lib/core`: 通用模型、种子数据、公共卡片组件
- `lib/shared`: 可跨模块复用的 UI 组件
- `lib/features`: 首页、知识库、日历、旅行模块
- `test`: 首批冒烟测试和导航测试

## 本地运行

```bash
flutter pub get
flutter run
```

## 质量检查

```bash
flutter analyze
flutter test
```

## 当前范围

- 先做本地离线原型，不接入账号和云同步
- 先做模块入口、总览页和静态演示数据
- 还未接入真实 Markdown 存储、数据库和导入导出

## 下一步建议

1. 接入真实本地存储：Markdown 文件 + SQLite/Drift
2. 为 Knowledge / Calendar / Travel 三个模块补最小 CRUD
3. 增加全局搜索、导入导出和跨模块关联
