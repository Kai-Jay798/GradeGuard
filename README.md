# GradeGuard 访问日志版

项目基于原学生成绩管理系统。开发版使用数据库 `grade_guard` 和本机地址 `http://127.0.0.1:8081/grade-guard/login`。原成绩系统使用的数据库名为 `grade_system`，运行在 8080 端口。

## 在这台电脑上使用

1. 双击 `Start-Local.cmd`。它会启动本机 MySQL 8.4 和 Tomcat 9。首次打开页面可能需要约 30 秒。保留运行窗口即可。
2. 打开 `http://127.0.0.1:8081/grade-guard/login`，切换到“管理员”。本机专用演示账号和密码保存在 `.runtime\本机演示登录.txt`。
3. 登录后在“系统概览”右上角进入“访问日志”或“账号变更存档”。双击 `Stop-Local.cmd` 可依次关闭新版网页与数据库。下次开机后双击 `Start-Local.cmd` 即可重新运行。

本机实例只监听回环地址。MySQL 端口为 13317，数据目录为 `.runtime\mysql\data`。如需重新编译，先停止新版，再在项目目录的 PowerShell 中运行 `.\Start-GradeGuard.ps1 -Local -Build`。

`.runtime` 保存本机数据库、账号配置及运行文件，已由 Git 忽略。请在提交课设源码时排除整个 `.runtime` 目录。

## 账号变更存档

管理员在 `/admin/account-archive` 查看近 30 天的记录，每页 50 条。可点击“立即刷新”，或打开“每 10 秒刷新”自动更新最新一页。自动刷新仅在页面可见时运行，每次请求会产生一条访问日志。

首次安装时为现有学生、教师、管理员建立初始档案，时间表示建档时间。此后 MySQL 触发器在同一事务内记录创建、登录名变更、密码变更和删除。管理员重置密码时，只有密码值实际改变才新增记录。网页端操作按角色和内部编号标注操作人，直接通过 SQL 修改的记录显示为“数据库操作”。

存档仅保留时间、变更类型、账号角色与内部编号、脱敏登录名和操作人标识。登录名超过 4 个字符时显示末两位，其余全部遮蔽。密码明文、密码哈希和表单内容均排除在存档之外。`.runtime\本机演示登录.txt` 是初始演示说明，改密后以实际设置为准。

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
SOURCE 06_account_archive.sql
SELECT COUNT(*) FROM grade_guard.student;
exit
```

本版的测试数据包含 15 名学生。已初始化过的开发库可跳过建库和数据导入。已有前四份脚本创建的对象时，依次执行第 05、06 份脚本。已有访问日志表时，只需使用具备建表、创建存储过程和触发器权限的数据库账号执行 `SOURCE 06_account_archive.sql`（MySQL 8.4）。

## 使用自行配置的数据库

在 GradeGuard 根目录打开 PowerShell。首次建库后若沿用上面的窗口，先执行 `Set-Location ..\..`。

```powershell
.\Start-GradeGuard.ps1
```

按提示输入开发库的 MySQL 账号和密码。运行账号需要在 `grade_guard` 上拥有查询、插入、更新、删除及执行存储过程的权限。启动脚本默认使用本机 Java 8、Tomcat 9 和 3306 端口，Tomcat 运行目录为 `.runtime\tomcat`。修改源码后用 `.\Start-GradeGuard.ps1 -Build` 重新打包。按 Ctrl+C 停止开发版。

## 验收

1. 访问 `http://127.0.0.1:8081/grade-guard/login`，使用开发库中的课设测试账号操作。
2. 管理员进入“系统概览”，点击“访问日志”。页面按写入顺序倒序展示近 30 天的记录，默认每页 50 条。当前请求在页面返回后写入，点击“刷新记录”可查看新记录。
3. 教师完成演示成绩录入后，管理员可查看“成绩已保存”或“无有效成绩”等业务结果。学生查询对应 `/student/grades`。
4. 请求路由采用模板，表单内容、查询参数和原始会话 ID 均从采集字段中排除。来源标识在本次应用运行期间可关联。程序启动时及之后每小时清理一次超过 30 天的日志。
5. 管理员打开“账号变更存档”，在另一个浏览器中用测试学生或教师账号修改密码。确认存档显示操作人、脱敏账号与“修改密码”，并确认普通账号无法查看存档。

## 访问日志筛选与分页

在“访问日志”页填写任意组合的开始时间、结束时间、来源标识、角色、方法、协议和 HTTP 状态码，点击“筛选”。所有条件同时生效。时间采用北京时间，包含结束分钟内的请求。来源标识支持前 4 至 32 位，点击表格中的来源可按完整标识筛选。应用重启后，同一来源会获得新标识。

每页可选 10、20、50 或 100 条。上一页、下一页和页码跳转会保留筛选条件，并以查询时的最大日志编号为界，避免后续请求影响翻页。点击“刷新记录”按当前条件重新查询并回到第一页，点击“重置”恢复默认列表。
