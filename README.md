# rime-xiaohe-fuzhu

macOS 上的小鹤双拼方案：平时打双拼，选错词时补 1 个辅码。仓库包含三部分：

- **输入法配置**：基于 [鼠须管](https://github.com/rime/squirrel) 和 [万象拼音 PRO](https://github.com/amzxyz/rime-wanxiang)，使用小鹤双拼和鹤形辅助码。
- **辅码字典**：查一个字的辅码、每个码的来历，以及重码词该补哪一码。离线网页，用浏览器打开即可。
- **Mac 应用**：把字典放进菜单栏，按 `⌃⌥F` 唤醒。

![辅码字典](docs/screenshot.png)

## 用法示例

`vidc` 的首选是“知道”。想打“直到”，就在末尾补上“到”的第 1 个辅码 `a`：

| 输入 | 首选 |
|---|---|
| `vidc` | 知道 |
| `vidca` | 直到 |
| `yiyiy` | 异议 |
| `womfyzyiyiyuima` | 我们有异议是吗 |

以上结果在没有上文和用户词库时测得。实际首选会随上文和选词习惯变化。

## 辅码规则

1. 第 1 码看字的开头部件，第 2 码看最后的部件，都拆到最小。例如“道”取辶和自，辅码是 `zz`。
2. 部件多数取名称的声母，zh、ch、sh 分别记作 `v`、`i`、`u`。
3. 拆不出部件时看笔画：横 `a`、竖 `l`、撇 `p`、点 `d`、折 `v`、捺 `n`。

日、月、目都是 `o`，这类固定键在字典的部件总表里有标注。

## 安装输入法配置

先安装[鼠须管](https://github.com/rime/squirrel/releases)，再执行：

```bash
git clone https://github.com/ArtistTop/rime-xiaohe-fuzhu.git
cd rime-xiaohe-fuzhu
./rime/install.sh
```

完成后从菜单栏的鼠须管图标选择“重新部署”。

脚本从上游下载万象拼音 PRO 15.14.2（约 38 MB，会核对 SHA-256）和语法模型（约 400 MB），写入 `~/Library/Rime`。覆盖不同内容的同名文件前，会备份到 `~/Library/Rime/backup-时间`。用户词库和已有的 `custom_phrase.txt` 不会改动。

主要设置：

| 设置 | 效果 |
|---|---|
| 直接辅助 | 双拼后直接接辅码，不需要引导键 |
| 参考上文选词 | 用刚上屏的内容辅助排序 |
| 候选旁显示辅码 | 按 `Ctrl+a` 切换 |
| 左 Shift、Caps Lock | 把已输入的编码按英文上屏 |
| 每页 9 个候选 | 可在 `wanxiang_pro.custom.yaml` 里修改 |

## 使用辅码字典

直接打开 `dict/index.html`，或编译 Mac 应用：

```bash
./app/build.sh
open ~/Applications/小鹤辅码字典.app
```

编译需要 Xcode 命令行工具（`xcode-select --install`），不需要管理员权限。支持 macOS 13 及以上，目前只在 macOS 27 上测试过。

- `⌃⌥F`：打开或隐藏。
- `Esc`：隐藏。输入法正在选字时，只取消选字。
- 菜单栏的“辅”：打开、设置登录时自动启动、退出。

## 数据说明

- 收录 6,763 个字和 15,965 个有重码的两字词，对应万象 15.14.2。其他版本的编码和首选可能不同。
- 两字词的打法用 Rime 引擎逐条测试过，测试时没有上文。
- 117 个字的拆法是推断的，字卡上有标注。编码以词库为准。
- 部件名称和记法是为方便记忆写的，不是鹤形官方说明。

发现错误可以提 Issue，请附上具体的字和你认为正确的拆法。

## 来源与许可

本仓库以 [GPL-3.0](LICENSE) 发布。`dict/data.js` 由以下数据整理、合并而成：

| 来源 | 用途 | 许可 |
|---|---|---|
| [万象拼音](https://github.com/amzxyz/rime-wanxiang) 15.14.2，作者 amzxyz | 读音、辅码、词语和词频 | CC BY 4.0 |
| [rime-fast-xhup](https://github.com/boomker/rime-fast-xhup)，作者 boomker | 单字的首末部件 | LGPL-3.0 |
| [CHISE IDS](https://github.com/chise/ids)，经 [cjkvi-ids](https://github.com/cjkvi/cjkvi-ids) 整理 | 部件所属的上级部件 | GPL-2.0-or-later |

词库和语法模型不包含在本仓库中，由安装脚本从上游下载，遵循各自的许可。

本项目与小鹤双拼、万象拼音、鼠须管的官方团队没有隶属关系。
