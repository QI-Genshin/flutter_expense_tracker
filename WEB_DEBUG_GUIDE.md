# Web调试说明

## 在Termux/Docker中运行Web版本

由于当前环境是Android手机的Termux/Docker，Web调试步骤如下：

### 方案1: 使用Chrome远程调试

1. **在开发机器上运行Flutter**：
```bash
cd expense_tracker
flutter run -d chrome --web-port=8080 --web-host=0.0.0.0
```

2. **在手机浏览器中访问**：
- 获取开发机器的IP地址
- 手机浏览器访问: `http://<电脑IP>:8080`

### 方案2: 本地编译后部署

1. **编译Web版本**：
```bash
flutter build web --release
```

2. **使用本地HTTP服务器**：
```bash
cd build/web
python3 -m http.server 8080
```

3. **手机访问**：
- 浏览器访问: `http://<电脑IP>:8080`

### 方案3: 使用Ngrok内网穿透

1. **安装ngrok**：
```bash
# 在电脑上安装
./ngrok http 8080
```

2. **获取公网URL**：
- 复制ngrok提供的URL

3. **手机访问ngrok URL**

## 已知限制

### Isar Web支持
- Isar 3.x 需要 `isar_web` 包
- Web版本数据存储在 IndexedDB
- 部分功能可能受限

### 依赖兼容性
| 依赖 | Web支持 |
|------|---------|
| Isar | ✅ 需要 isar_web |
| flutter_riverpod | ✅ 完全支持 |
| go_router | ✅ 完全支持 |
| fl_chart | ✅ 完全支持 |
| path_provider | ⚠️ 部分支持 |
| share_plus | ⚠️ 有限支持 |
| file_picker | ⚠️ 有限支持 |

## 启用Isar Web支持

如果需要完整Web支持，添加依赖：

```yaml
dependencies:
  isar_web: ^1.0.0
```

并修改数据库初始化逻辑。

## 建议

对于移动端开发和测试，推荐使用：
- Android模拟器
- iOS模拟器（Mac）
- 热重载功能 (`flutter run`)

Web更适合UI预览和设计验证。
