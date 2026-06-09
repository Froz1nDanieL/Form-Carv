# FormCarv / 肌刻

面向健身房增肌减脂人群的训练记录与形体管理 App。当前阶段聚焦训练记录 MVP：动作库、开始训练、训练历史。

## 项目结构

- `formcarv_backend/formcarv`: Spring Boot 后端
- `formcarv_app`: Flutter 前端

## 后端数据库

后端默认使用 PostgreSQL：

```text
jdbc:postgresql://localhost:5432/formcarv
```

默认账号密码：

```text
POSTGRES_USER=postgres
POSTGRES_PASSWORD=123456
```

也可以通过环境变量覆盖：

```powershell
$env:POSTGRES_URL="jdbc:postgresql://localhost:5432/formcarv"
$env:POSTGRES_USER="postgres"
$env:POSTGRES_PASSWORD="123456"
```

启动前请先创建数据库：

```sql
CREATE DATABASE formcarv;
```

应用启动时会自动创建缺失的表，并补齐内置动作库种子数据；已有训练记录不会因重启被清空。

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

## 前端启动

```powershell
cd formcarv_app
flutter pub get
flutter run
```

前端调试后端地址：

- 真机 / Web / Windows：`http://10.19.6.140:8080`
