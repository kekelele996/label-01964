# 使用官方 nginx 镜像，支持多架构 (amd64/arm64)
FROM nginx:alpine

# 复制前端文件到 nginx 默认目录
COPY frontend/ /usr/share/nginx/html/

# 暴露端口
EXPOSE 80

# 启动 nginx
CMD ["nginx", "-g", "daemon off;"]
