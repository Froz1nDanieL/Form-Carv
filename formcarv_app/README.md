# FormCarv App

FormCarv / 肌刻 Flutter 前端。当前 MVP 包含首页健康检查、动作库、开始训练、训练历史。

## 启动方式

```powershell
cd formcarv_app
flutter pub get
flutter run
```

请先启动后端：

```powershell
cd ..\formcarv_backend\formcarv
.\mvnw.cmd spring-boot:run
```

Android 模拟器访问 `http://10.0.2.2:8080`，Windows / Web 调试访问 `http://localhost:8080`。
