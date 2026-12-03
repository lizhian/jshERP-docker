# jshERP-docker

从 [jshERP 上游 Tags](https://github.com/jishenghua/jshERP/tags) 构建后端镜像与前端静态文件。两个 Workflow 都从 GitHub Actions 的 **Run workflow** 手动触发，各自获取触发时的最新上游 tag。

## 后端镜像

**Publish backend image** 推送 `ghcr.io/lizhian/jsherp-docker`，支持 `linux/amd64` 和 `linux/arm64`。默认发布上游同名 tag 和 `latest`。填写 `image_tag` 时，自定义 tag 替换上游同名 tag，并同时更新 `latest`。

```sh
docker run --rm -p 9999:9999 --env-file backend.env \
  --mount type=volume,source=jsherp-uploads,target=/app/uploads \
  ghcr.io/lizhian/jsherp-docker:latest
```

在 `backend.env` 中设置 `SPRING_DATASOURCE_URL`、`SPRING_DATASOURCE_USERNAME`、`SPRING_DATASOURCE_PASSWORD`、`SPRING_REDIS_HOST`、`SPRING_REDIS_PORT` 和 `SPRING_REDIS_PASSWORD`。MySQL 和 Redis 需能从容器访问。首次部署按[上游部署文档](https://www.gyjerp.com/doc/archive/deploy.html)导入与版本匹配的 `jsh_erp.sql`，登录后修改上游默认密码。

## 前端 Release

**Publish frontend release** 将 `jshERP-web.zip` 上传到 [GitHub Releases](https://github.com/lizhian/jshERP-docker/releases) 中的上游同名版本。重复构建同一个版本会保留已有 ZIP。

解压到 Web 站点根目录，将 `/jshERP-boot/` 代理至后端的 `http://<backend>:9999/jshERP-boot/`。前端和后端应使用同一上游版本。
