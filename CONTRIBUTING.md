# 开发与验收

发布包准备：运行 `python scripts/release.py`（Python 3.11+），详见 [发布指南](docs/releasing.md)。
发布目录采用白名单，不包含 `output/`、`phi4-demo/` 或参考仓库；本地文件保持不动。

正式入口是 `lib.typ`，生产源码仅依赖 `src/` 与 CeTZ；示例共享数据放在 `examples/data/`，测试通过相对导入复用。`phi4-demo/` 是独立历史代码，不参与正式库 API 演进。

## 本地检查

安装 Typst CLI 0.15.0 或更高版本（本次使用 0.15.1），确保可以使用 CeTZ 0.5.3。编译手册还需 tidy 0.4.3。在仓库根目录运行以下命令。

```sh
python3 scripts/check.py
python3 scripts/layout_metrics.py
```

PowerShell 用户也可以用以下命令执行回归测试。

```powershell
./scripts/check.ps1
```

脚本编译全部 `tests/*check.typ`、全部顶层示例，检查非法输入的错误信息，并生成 PDF/PNG 到 `output/`。示例发生视觉变化后，仍需打开对应 PNG 检查箭头、标注、交叉与页面边界；编译成功不等于排版合格。

两个检查脚本共用 `tests/invalid-cases.json`。交叉统计脚本 `scripts/layout_metrics.py` 会对比 18 张图开关推断前后的中心线交叉数。曲线采样为 96 段，每对无公共端点的边最多计一次。检查 `output/multiloop-auto.pdf` 与 `output/momentum-loops.pdf` 可核对梯形横档、保留的光子交叉和动量标注。

更新 README 示例后运行 `python3 scripts/readme_examples.py`，一并提交 `docs/readme-examples/` 下的配套源码和 SVG。临时构建产物留在 `output/`。

## 模块职责

| 模块 | 职责 |
|---|---|
| `model.typ`、`styles.typ` | 声明规范化、参数与预设校验 |
| `layout.typ`、`constraints.typ` | 自动布局、主线/外腿约束与边路由 |
| `inference.typ` | 开放费米子主线、交换线分层和梯形拓扑识别 |
| `geometry.typ`、`paths.typ` | 中心路径、采样弧长与顶点裁剪 |
| `strokes.typ`、`crossings.typ` | 波纹采样和局部交叉缺口 |
| `annotations.typ`、`render.typ` | 箭头、动量及 CeTZ 元素 |

## 修改约定

- 保持 from→to 的方向语义；粒子流向与动量方向独立。
- 显式坐标和路径不能被自动布局静默覆盖，冲突须给出可操作的错误。
- 新接口同步更新 `docs/api.md` / `docs/layout.md`；至少添加一个可复现示例。
- 几何或布局改动应覆盖成功案例与约束冲突，并运行 QED 树级至两圈回归和两至四圈的多理论图集。
- 提交前运行 `git diff --check`，确认没有临时源码或生成文件进入提交。
