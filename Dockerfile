FROM --platform=$BUILDPLATFORM node:22-bookworm AS frontend-build
WORKDIR /src
COPY upstream/jshERP-web/package*.json ./
RUN if [ -f package-lock.json ]; then npm ci --legacy-peer-deps; else npm install --legacy-peer-deps; fi
COPY upstream/jshERP-web/ ./
RUN NODE_OPTIONS=--openssl-legacy-provider npm run build && test -s dist/index.html
COPY upstream/LICENSE dist/LICENSE

FROM scratch AS frontend
COPY --from=frontend-build /src/dist/ /

FROM --platform=$BUILDPLATFORM maven:3.9-eclipse-temurin-8 AS backend-build
WORKDIR /src
COPY upstream/jshERP-boot/ ./
RUN mvn -B -ntp -Dmaven.test.skip=true -Dassembly.skipAssembly=true package \
    && test -s target/jshERP.jar \
    && mkdir uploads

FROM eclipse-temurin:8-jre-jammy AS backend
WORKDIR /app
COPY --from=backend-build /src/target/jshERP.jar ./
COPY --from=backend-build --chown=10001:10001 /src/uploads/ ./uploads/
COPY upstream/LICENSE ./LICENSE
ENV FILE_PATH=/app/uploads \
    SERVER_TOMCAT_BASEDIR=/tmp/jshERP-tomcat
USER 10001:10001
EXPOSE 9999
CMD ["java", "-jar", "jshERP.jar"]
