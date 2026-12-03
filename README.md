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

### 用 Docker Compose 部署后端

首次部署时，在 MySQL 中新建空的 `jsh_erp` 库，导入与后端版本匹配的初始化 SQL（[v3.6 的 `jsh_erp.sql`](https://github.com/jishenghua/jshERP/blob/v3.6/jshERP-boot/docs/jsh_erp.sql)）。脚本包含 `DROP TABLE`，只对新建的空库执行。

把后端服务加到 `compose.yaml`，直接在 `environment` 里填写连接参数。

```yaml
services:
  jsherp-backend:
    image: ghcr.io/lizhian/jsherp-docker:v3.6
    restart: unless-stopped
    ports:
      - "127.0.0.1:9999:9999"
    environment:
      SPRING_DATASOURCE_URL: "jdbc:mysql://mysql:3306/jsh_erp?useUnicode=true&characterEncoding=utf8&useCursorFetch=true&defaultFetchSize=500&allowMultiQueries=true&rewriteBatchedStatements=true"
      SPRING_DATASOURCE_USERNAME: "jsherp"
      SPRING_DATASOURCE_PASSWORD: "替换为 MySQL 密码"
      SPRING_REDIS_HOST: "redis"
      SPRING_REDIS_PORT: "6379"
      SPRING_REDIS_PASSWORD: "替换为 Redis 密码"
    volumes:
      - jsherp-uploads:/app/uploads

volumes:
  jsherp-uploads:
```

- 将 `mysql` 和 `redis` 换成同一 Docker 网络里的实际服务名。如果连接其他机器上的服务，填写后端容器能访问的内网地址或域名。[Compose 网络说明](https://docs.docker.com/compose/how-tos/networking/)
- 真实密码填在部署机的 Compose 文件里。密码中的字面 `$` 写成 `$$`。[Compose 变量语法](https://docs.docker.com/reference/compose-file/interpolation/)
- 示例将 `9999` 绑定到宿主机回环地址，供同机 Nginx 反代。如果 Nginx 也在同一 Docker 网络，可以直接代理到 `http://jsherp-backend:9999/jshERP-boot/`。

```sh
docker compose up -d
docker compose logs -f jsherp-backend
```

## 前端 Release

**Publish frontend release** 将 `jshERP-web.zip` 上传到 [GitHub Releases](https://github.com/lizhian/jshERP-docker/releases) 中的上游同名版本。重复构建同一个版本会保留已有 ZIP。

解压到 Web 站点根目录，将 `/jshERP-boot/` 代理至后端的 `http://<backend>:9999/jshERP-boot/`。前端和后端应使用同一上游版本。
