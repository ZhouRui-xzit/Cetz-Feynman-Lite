# 开发与验收

发布包准备：运行 `python scripts/release.py`（Python 3.11+），详见 [发布指南](docs/releasing.md)。
发布目录采用白名单，不包含 `output/`、`phi4-demo/` 或参考仓库；本地文件保持不动。

正式入口是 `lib.typ`，生产源码仅依赖 `src/` 与 CeTZ；示例共享数据放在 `examples/data/`，测试通过相对导入复用。`phi4-demo/` 是独立历史代码，不参与正式库 API 演进。

## 本地检查

安装 Typst CLI（当前验收 0.15.0），确保可以使用 CeTZ 0.5.2。Windows 在仓库根目录运行：

```powershell
./scripts/check.ps1
```

脚本编译全部 `tests/*check.typ`、全部顶层示例，检查非法输入的错误信息，并生成 PDF/PNG 到 `output/`。示例发生视觉变化后，仍需打开对应 PNG 检查箭头、标注、交叉与页面边界；编译成功不等于排版合格。

其他平台可单独执行 `typst compile tests/check.typ output/check.pdf --root .` 等命令；完整验收脚本使用 PowerShell。构建产物不提交，保留本地预览即可。

## 模块职责

| 模块 | 职责 |
|---|---|
| `model.typ`、`styles.typ` | 声明规范化、参数与预设校验 |
| `layout.typ`、`constraints.typ` | 自动布局、主线/外腿约束与边路由 |
| `geometry.typ`、`paths.typ` | 中心路径、采样弧长与顶点裁剪 |
| `strokes.typ`、`crossings.typ` | 波纹采样和局部交叉缺口 |
| `annotations.typ`、`render.typ` | 箭头、动量及 CeTZ 元素 |

## 修改约定

- 保持 from→to 的方向语义；粒子流向与动量方向独立。
- 显式坐标和路径不能被自动布局静默覆盖，冲突须给出可操作的错误。
- 新接口同步更新 `docs/api.md` / `docs/layout.md`；至少添加一个可复现示例。
- 几何或布局改动应覆盖成功案例与约束冲突，并运行 QED 树级至两圈回归。
- 提交前运行 `git diff --check`，确认没有临时源码或生成文件进入提交。
