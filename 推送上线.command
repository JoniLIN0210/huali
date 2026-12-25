#!/bin/bash
# 双击：把这个文件夹里的花历更新到网上。第一次会带着建仓库、开网页。
cd "$(dirname "$0")" || exit 1
NAME=huali; OWNER=JoniLIN0210
R="${HUALI_REMOTE:-https://github.com/$OWNER/$NAME.git}"; SITE="https://jonilin0210.github.io/$NAME/"
bye() { echo ""; read -n 1 -s -r -p "按任意键关闭"; echo ""; exit "$1"; }
[ -d .git ] || { git init -q && git symbolic-ref HEAD refs/heads/main; }
git remote get-url origin >/dev/null 2>&1 || git remote add origin "$R"
git config user.name >/dev/null || git config user.name "$OWNER"
git config user.email >/dev/null || git config user.email "$OWNER@users.noreply.github.com"
FIRST=0
if ! git ls-remote origin >/dev/null 2>&1; then
  FIRST=1
  echo "第一次上线，先在 GitHub 建一个仓库。"
  echo "网页马上打开，名字已经填好。选 Public，其他都不用改，点最下面绿色的 Create repository。"
  sleep 2; open "https://github.com/new?name=$NAME&visibility=public"
  echo ""; read -r -p "建好以后回到这个窗口，按回车继续…"
  git ls-remote origin >/dev/null 2>&1 || { echo "❌ 还找不到这个仓库。看看名字是不是 $NAME，或者网络有没有连上，然后再双击一次。"; bye 1; }
fi
if git fetch -q origin main 2>/dev/null && [ -n "$(git log --oneline HEAD..origin/main 2>/dev/null || git log --oneline origin/main)" ]; then echo "❌ 网上有更新的改动，先别推，告诉 Claude 一声。"; bye 1; fi
git ls-remote --heads origin main 2>/dev/null | grep -q main || FIRST=1
git add -A || { echo "❌ 添加文件失败，把上面的提示发给 Claude。"; bye 1; }
git diff --cached --quiet || git commit -q -m "更新花历 $(date +%Y-%m-%d)" || { echo "❌ 提交失败，把上面的提示发给 Claude。"; bye 1; }
[ "$FIRST" = 1 ] && echo "正在上传，大约 45 MB，要等一会儿…" || echo "正在上传…"
git config http.postBuffer 157286400
git push -q -u origin main || { echo "❌ 上传没成功，把上面的提示发给 Claude。"; bye 1; }
if [ "$FIRST" = 1 ]; then
  echo ""; echo "✅ 文件传好了。最后一步：打开网页。"
  echo "设置页马上打开。在 Branch 那里把 None 换成 main，点 Save。"
  sleep 2; open "https://github.com/$OWNER/$NAME/settings/pages"
  echo ""; echo "过一两分钟，花历就在 $SITE"
else
  echo ""; echo "✅ 更新好了，一两分钟后 $SITE 就是新版。"
fi
bye 0
