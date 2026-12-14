# GradeGuard 访问日志版

项目基于原学生成绩管理系统。开发版使用数据库 `grade_guard` 和本机地址 `http://127.0.0.1:8081/grade-guard/login`。原成绩系统使用的数据库名为 `grade_system`，运行在 8080 端口。

## 在这台电脑上使用

1. 双击 `Start-Local.cmd`。它会启动本机 MySQL 8.4 和 Tomcat 9。首次打开页面可能需要约 30 秒。保留运行窗口即可。
2. 打开 `http://127.0.0.1:8081/grade-guard/login`，切换到“管理员”。本机专用演示账号和密码保存在 `.runtime\本机演示登录.txt`。
3. 登录后点击“系统概览”右上角的“访问日志”。双击 `Stop-Local.cmd` 可依次关闭新版网页与数据库。下次开机后双击 `Start-Local.cmd` 即可重新运行。

本机实例只监听回环地址。MySQL 端口为 13317，数据目录为 `.runtime\mysql\data`。如需重新编译，先停止新版，再在项目目录的 PowerShell 中运行 `.\Start-GradeGuard.ps1 -Local -Build`。

`.runtime` 保存本机数据库、账号配置及运行文件，已由 Git 忽略。请在提交课设源码时排除整个 `.runtime` 目录。

## 在其他环境首次准备数据库

启动本机 MySQL 8.4。在 GradeGuard 文件夹打开 PowerShell，执行以下命令。按提示输入有建库权限的 MySQL 用户名和密码。

```powershell
Set-Location .\grade-system\sql
$dbUser = Read-Host 'MySQL user'
& 'C:\Program Files\MySQL\MySQL Server 8.4\bin\mysql.exe' --host=127.0.0.1 --port=3306 --default-character-set=utf8mb4 --user=$dbUser -p
```

在 `mysql>` 下执行 `SHOW DATABASES LIKE 'grade_guard';`。如果结果为空，按以下顺序逐个执行，每步成功后继续。先创建触发器，再导入课设模拟数据，确保成绩等级和绩点随导入计算。

```sql
SOURCE 01_create_database.sql
SOURCE 03_procedures_triggers.sql
SOURCE 02_test_data.sql
SOURCE 04_views.sql
SOURCE 05_access_log.sql
SELECT COUNT(*) FROM grade_guard.student;
exit
```

本版的测试数据包含 15 名学生。已初始化过的开发库可跳过建库和数据导入。如果已具备前四份脚本创建的对象，单独执行 `SOURCE 05_access_log.sql` 即可增加访问日志表。

## 使用自行配置的数据库

在 GradeGuard 根目录打开 PowerShell。首次建库后若沿用上面的窗口，先执行 `Set-Location ..\..`。

```powershell
.\Start-GradeGuard.ps1
```

按提示输入开发库的 MySQL 账号和密码。运行账号需要在 `grade_guard` 上拥有查询、插入、更新、删除及执行存储过程的权限。启动脚本默认使用本机 Java 8、Tomcat 9 和 3306 端口，Tomcat 运行目录为 `.runtime\tomcat`。修改源码后用 `.\Start-GradeGuard.ps1 -Build` 重新打包。按 Ctrl+C 停止开发版。

## 验收

1. 访问 `http://127.0.0.1:8081/grade-guard/login`，使用开发库中的课设测试账号操作。
2. 管理员进入“系统概览”，点击“访问日志”。页面按写入顺序展示最近 50 条记录。当前请求在页面返回后写入，刷新后可见。
3. 教师完成演示成绩录入后，管理员可查看“成绩已保存”或“无有效成绩”等业务结果。学生查询对应 `/student/grades`。
4. 请求路由采用模板，表单内容、查询参数和原始会话 ID 均从采集字段中排除。来源标识在本次应用运行期间可关联。程序启动时及之后每小时清理一次超过 30 天的日志。

此版本覆盖采集和最近记录查看。日志组合筛选、完整分页、统计图表和大模型分析属于后续开发内容。
