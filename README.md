# 茹于飞 · 个人作品集（CloudBase + GitHub 部署指南）

纯静态单页站点，**没有构建步骤**：根目录的 `index.html` 就是最终产物，其余都是静态资源。
仓库推送到 GitHub 后，用腾讯云开发（CloudBase）**静态网站托管 → Git 仓库部署**，之后每次 push 都能一键/自动更新。

---

## 一、目录结构

```
个人网站/
├── index.html              # 首页（唯一入口，已由 portfolio.html 改名）
├── assets/
│   ├── vendor/             # 本地化的 Tailwind / Lucide，避免国内访问 CDN 卡顿
│   ├── videos/             # 项目演示视频（约 33 MB）
│   ├── posters/  logos/    # 海报、项目 Logo
│   └── resume.pdf          # 在线简历（导航栏“简历”按钮指向它）
├── 知乎/  文创平台/  项目助手/   # 各项目截图
├── 华南理工大学国际校区.jpg 等  # 教育背景插图
├── tools/preview.mjs       # 本地预览用静态服务器
├── .gitignore
└── README.md
```

> 部署时只需要 `index.html` + `assets/` + 上面这些图片目录，已全部使用**相对路径**，因此站点放在根路径下可以直接访问。

## 二、本地预览（可选，改完先看效果）

仓库自带一个零依赖的静态服务器（只用 Node，无需联网装包）：

```powershell
cd G:\个人网站
node tools\preview.mjs . 4173
# 浏览器打开 http://127.0.0.1:4173
```

也可以用任意静态服务器，例如 `npx --yes serve -l 4173 .` 或 VS Code 的 Live Server。

---

## 三、推送到 GitHub

1. 打开 https://github.com/new 新建仓库，例如 `portfolio`；
   - **不要**勾选 “Add a README / .gitignore / license”，保持空仓库；
   - 可见性建议 **Public**（个人作品集需要给别人看，且 CloudBase 用公开仓库部署最省事）。
2. 本目录已经初始化好 git 并完成首次提交，只需补上远程地址：

```powershell
cd G:\个人网站

git remote add origin https://github.com/<你的GitHub用户名>/portfolio.git
git branch -M main
git push -u origin main
```

推送时若要求登录，用 **Personal Access Token**（GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic) → 勾选 `repo`）作为密码；或先装 GitHub CLI 执行 `gh auth login`。

## 四、CloudBase 静态网站托管 · Git 仓库部署（推荐）

控制台入口：<https://tcb.cloud.tencent.com/dev#/static-hosting>

1. **创建环境**：地域选 **上海**（静态网站托管目前只在上海提供），套餐选按量计费/免费额度即可。
2. **开通静态网站托管**：普通账号需在该页面手动「开通」一次；刚开通时状态显示“初始化中”，等它变成可用再上传。
3. **新建部署 → Git 仓库 → 公开仓库**：
   - 仓库 URL：`https://github.com/<用户名>/portfolio.git`
   - 分支：`main`
4. **构建配置**（本项目无构建，全部留空最省事）：

   | 配置项 | 填写 |
   | --- | --- |
   | 项目框架 | 其他 |
   | 安装命令 | *留空* |
   | 构建命令 | *留空* |
   | 构建产物目录 | `.` |
   | 部署路径 | `/` |

5. 点击**部署**，日志出现 `✔ Successfully uploaded N file(s)`、`Finished, code: 0` 即成功。
6. 访问默认域名：`https://<环境ID>.tcloudbaseapp.com`

> 只要 `index.html` 在产物目录根部，访问 `/` 就会返回首页；后续在控制台点「重新部署」即可拉取最新代码（部分环境支持配置 push 自动触发）。

## 五、绑定自己的域名（可选）

1. 静态托管 → 设置 → **自定义域名** → 添加域名，按提示到 DNS 添加 CNAME（指向默认域名）。
2. 域名解析到腾讯云国内节点前必须完成 **ICP 备案**（在腾讯云「网站备案」提交，需域名实名 + 身份证/主体材料，周期约 7–20 个工作日）。
3. 未备案的域名也能先用默认 `*.tcloudbaseapp.com` 域名访问，分享链接同样可用。

## 六、日常更新流程

```powershell
cd G:\个人网站
# 改完内容后
git add -A
git commit -m "更新项目经历"
git push
```

然后到 CloudBase 控制台点「重新部署」（部署记录里也可以回滚到旧版本）。

## 七、以后想换成 196 MB 原片怎么办（可选）

GitHub 单文件上限 100 MB，所以原片**不能走 Git**；但静态托管本身单文件支持到 50 TB，用命令行直接传就行：

```powershell
npm i -g @cloudbase/cli
tcb login
cd G:\个人网站
tcb hosting deploy -e <环境ID>
```

两个前提，否则体验会很差：

1. 原片 `moov` 索引在文件末尾（第 205,990,226 字节），浏览器必须**下完整个 196 MB** 才能播第一帧，先做无损重封装（不重新编码，约 10 秒）：

   ```powershell
   ffmpeg -i "C:\Users\Administrator\Desktop\黑客松视频\成品\新版字幕.mp4" -c copy -movflags +faststart "新版字幕-faststart.mp4"
   ```

2. 现在视频是「进入视口就播放」，换成 196 MB 原片后意味着**每个滚到项目区的人都会开始下载 196 MB**。要么接受这一点（个人版流量够），要么把 `index.html` 末尾脚本里的自动播放改成点击播放。

更省事的替代：原片放云存储 COS / 腾讯云点播 / B 站，页面加一个「观看高清版 ↗」外链，站点只保留 33 MB 预览版，仓库和流量都不受影响。

## 八、几点说明

- **依赖已本地化**：Tailwind（`assets/vendor/tailwind-3.4.17.js`）和 Lucide 图标库已下载到仓库，不再走国外 CDN；Google Fonts 与像素字体改为**非阻塞**加载，国内拿不到时会自动回退到系统字体，不影响排版可用性。
- **中文文件名/目录名**（`知乎/1.png` 等）浏览器会自动做百分号编码，正常访问；若某天遇到 404，把目录改成英文（如 `projects/zhihu/`）并同步改 `index.html` 里的路径即可，最稳。
- **视频**：`assets/videos/新版字幕.web.mp4` 是 1920×1080、2 分 52 秒、1.6 Mbps 的网页版（33 MB），已带 faststart，可边下边播。播放逻辑在 `index.html` 末尾：用 `IntersectionObserver` 监听，**滚动到视频露出 50% 时自动播放，滚出视口自动暂停**；同时 `preload="none"`，没滚到项目区的人**一个字节都不会下载**。用户自己点暂停后不会被自动续播，点播放后恢复自动逻辑；切到后台标签页也会暂停。
  - 想改触发时机：调脚本里的 `threshold`（0.5 = 露出一半才播，0.3 会更早）。
  - 原片（196 MB）的处理见上一节。
- **截图与海报已转 WebP**：`知乎/`、`文创平台/`、`项目助手/` 下的 PNG 与两张 `assets/posters/*.png` 统一转成同尺寸 WebP（q85），合计 12.6 MB → 1.9 MB。原因是这些 PNG 里装的是照片和 UI 截图，用 PNG 存等于白占 6 倍体积——线上实测滚到「图加文创」卡片时一次要下 8.1 MB，主要原因就是它们。
- **图片按显示尺寸重压过**：`zhihu-project.png`（1623² → 192²，1.13 MB → 35 KB）、`西南交通大学.jpg`（3510² → 224²，1.25 MB → 23 KB，它其实是 56px 的校徽）、两张校园照（1620px → 1280px，约 445/431 KB → 176/177 KB）、`华南理工大学校徽.png`（67 KB → 31 KB）。首屏从 4.85 MB 降到 **约 2 MB**。原始大图可从 git 历史恢复（`git log -- 文件名`）。
- **未纳入仓库的本地文件**：`人物.png`、`人物2.png`、`人物透明底.png`、`人物透明底_裁剪.png`、`抠图预览.png`、`项目助手.jpg`、`简历高清图_20261210/` 首页均未引用，已在 `.gitignore` 排除，避免仓库和流量浪费；需要一起上传时删掉对应行再 `git add -f` 即可。
- 根路径部署会覆盖该环境根目录下的同名文件；同一环境要放多个站点时，请改用子路径（如 `/portfolio`）并确保页面用相对路径（本项目已满足）。
