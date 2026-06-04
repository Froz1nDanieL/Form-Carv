# FormCarv / 肌刻

面向健身房增肌减脂人群的训练记录与形体管理 App。当前阶段聚焦训练记录 MVP：动作库、开始训练、训练历史。

## 项目结构

- `formcarv_backend/formcarv`: Spring Boot 后端
- `formcarv_app`: Flutter 前端

## 后端启动

```powershell
cd formcarv_backend\formcarv
.\mvnw.cmd spring-boot:run
```

如果本机 Maven wrapper 不可用，也可以临时使用：

```powershell
mvn spring-boot:run
```

后端默认地址：

- 健康检查：`http://localhost:8080/api/health`
- 动作库：`http://localhost:8080/api/exercises`
- H2 控制台：`http://localhost:8080/h2-console`

H2 JDBC URL：

```text
jdbc:h2:mem:formcarv
```

## 前端启动

```powershell
cd formcarv_app
flutter pub get
flutter run
```

前端调试地址策略：

- Android 模拟器：`http://10.0.2.2:8080`
- Web / Windows / 本机调试：`http://localhost:8080`
