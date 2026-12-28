#!/bin/zsh
# 安装万象拼音 PRO（鹤形辅码版）和本仓库的配置。
# 覆盖同名文件前会先备份；不改动用户词库（*.userdb）和已有的 custom_phrase.txt。
set -eu
src=${0:A:h}
dest=${RIME_DIR:-$HOME/Library/Rime}
ver=15.14.2
sha=7f6e47a4d33a2ec055b4ded7493548a6606d864bd92fdeb5a3449962e39db19d
gram=wanxiang-lts-zh-hans.gram
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

echo "下载万象拼音 PRO $ver"
curl -fL --progress-bar -o "$tmp/w.zip" "https://github.com/amzxyz/rime-wanxiang/releases/download/v$ver/rime-wanxiang-flypy-fuzhu.zip"
[[ $(shasum -a 256 "$tmp/w.zip" | cut -d' ' -f1) == $sha ]] || { echo "校验值不一致，已停止，未改动任何文件。" >&2; exit 1; }
mkdir "$tmp/new"; unzip -q "$tmp/w.zip" -d "$tmp/new"
cp "$src"/*.custom.yaml "$tmp/new/"

mkdir -p "$dest"
[[ -e "$dest/custom_phrase.txt" ]] && rm "$tmp/new/custom_phrase.txt"
backup="$dest/backup-$(date +%Y%m%d-%H%M%S)"
(cd "$tmp/new" && find . -type f -print0) | while IFS= read -r -d '' f; do
  if [[ -e "$dest/$f" ]] && ! cmp -s "$tmp/new/$f" "$dest/$f"; then
    mkdir -p "$backup/${f:h}"; cp -p "$dest/$f" "$backup/$f"
  fi
done
ditto "$tmp/new" "$dest"

if [[ ! -e "$dest/$gram" ]]; then
  echo "下载语法模型（约 400 MB）"
  curl -fL --progress-bar -o "$dest/$gram.part" "https://github.com/amzxyz/rime-wanxiang-data/releases/download/LTS/$gram"
  mv "$dest/$gram.part" "$dest/$gram"
fi

echo "已安装到 $dest"
[[ -d "$backup" ]] && echo "被覆盖的旧文件备份在 $backup"
echo "请从菜单栏的鼠须管图标选择“重新部署”。"
