# 仅用于「云托管 / CloudRun」方案；静态网站托管不需要本文件。
FROM nginx:1.27-alpine

# 站点为纯静态文件，直接拷贝到 nginx 默认站点目录
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY . /usr/share/nginx/html

EXPOSE 80
