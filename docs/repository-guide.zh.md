# CeTZ Feynman Lite

纯 Typst 的轻量费曼图绘图库，基于 CeTZ 0.5.3。支持传播子样式、粒子流向、独立动量标注，以及无需逐点坐标的可选布局约束。

正式入口为 `lib.typ`。运行需 **Typst CLI 0.15.0** 或以上版本（本次验收使用 0.15.1）；首次编译需要下载 CeTZ 包或已有本地缓存。正式库不依赖 Python。

## 快速开始

在项目根目录创建 Typst 文件：

```typst
#import "@preview/cetz:0.5.3"
#import "lib.typ": feynman

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "a", (particle: "fermion", momentum: (label: $p$, label-offset: auto))),
    ("a", "b", (particle: "fermion")),
    ("b", "o", (particle: "fermion")),
    ("a", "b", (particle: "photon")),
    incoming: ("i",), outgoing: ("o",),
  )
})
```

这会绘制电子自能图：电子线水平排列，光子弧位于上方。坐标、间距使用画布单位，线宽使用 Typst 长度。跨目录导入时调整 `lib.typ` 相对路径。

```powershell
# 在仓库根目录执行
New-Item -ItemType Directory -Force output | Out-Null
typst compile examples/quickstart.typ output/quickstart.pdf --root .
typst compile examples/bhabha.typ output/bhabha.pdf --root .
./scripts/check.ps1
```

也可运行 `python3 scripts/check.py` 完成相同的检查，再用 `python3 scripts/layout_metrics.py` 统计图集中的中心线交叉。

## 可以做什么

- scalar、fermion、photon、gluon、ghost、double 预设，可注册自己的样式。
- 直线、圆弧、贝塞尔、自环和平行边；点、叉、圆和 blob 顶点。
- 粒子流向和动量箭头独立控制；正电子箭头可与动量方向相反。
- 设置 `momentum: (label: $k_1$, label-offset: auto)`，按实际字号和画布比例为动量标签留出与自身箭头的间距。默认固定偏移为 0.20。
- 默认识别开放费米子主线和规则的二外腿、四外腿梯形图。用 `layout: (infer: false)` 保留基础布局。
- 自动链/环布局，或通过 `main-lines`、外腿顺序、跨接边 `side/level` 控制构图。
- `layout.external-gap` 调整外腿展开间距，默认 2.4。
- `crossing-gap` 可切断下层光子波纹的局部区间，支持透明背景。

## 示例导航

| 示例 | 内容 |
|---|---|
| [quickstart.typ](../examples/quickstart.typ) | 最小三线顶点，CeTZ 画布组合 |
| [gallery.typ](../examples/gallery.typ) | 全部传播子、顶点、曲线和标注 |
| [topology.typ](../examples/topology.typ) | 自动链、triangle、box、穿点避让 |
| [qed.typ](../examples/qed.typ) | 带动量的电子–μ 子散射、康普顿 s 道 |
| [compton-u.typ](../examples/compton-u.typ) | 康普顿 u 道，入射/出射和动量说明 |
| [bhabha.typ](../examples/bhabha.typ) | Bhabha s/t 道及正电子箭头 |
| [gluons.typ](../examples/gluons.typ) | 三/四胶子顶点、胶子交换，以及胶子/鬼场/夸克圈自能示例 |
| [qcd-processes.typ](../examples/qcd-processes.typ) | qQ、qg、gg 散射，树级、一圈 box 与两圈 planar double box |
| [ew-decays.typ](../examples/ew-decays.typ) | W、Z、顶夸克、μ 子衰变，以及 WZ/WW 一圈箱图 |
| [penguin.typ](../examples/penguin.typ) | CeTZ 风格 b → sγ 电磁企鹅图，带动量标注 |
| [penguin-auto.typ](../examples/penguin-auto.typ) | 同一企鹅图的纯自动布局，无坐标、控制点或布局约束 |
| [qed-loops.typ](../examples/qed-loops.typ) | 10 个 QED 自动布局案例，覆盖树级至两圈 |
| [qed-layout.typ](../examples/qed-layout.typ) | 同一批 QED 图的默认/约束布局对照 |
| [multiloop.typ](../examples/multiloop.typ) | QED、QCD、φ⁴ 和 Yukawa 理论的 18 张两至四圈参考图 |
| [multiloop-auto.typ](../examples/multiloop-auto.typ) | 同一组无坐标拓扑的基础布局和自动识别对照 |
| [momentum-loops.typ](../examples/momentum-loops.typ) | 46 个独立圈动量的标注与方向 |
| [photon-crossings.typ](../examples/photon-crossings.typ) | 光子交叉缺口、彩色与透明背景 |

编译结果写入 `output/`，不纳入版本控制。多页 PNG 使用 `output/name-{p}.png`；所有示例及预览均可由检查脚本重新生成。

## 文档

- [图文入门源码](quickstart.typ)：CeTZ 风格代码与效果并排，包含无坐标顶点定制和完整康普顿案例。编译：`typst compile docs/quickstart.typ output/docs-quickstart.pdf --root .`。
- [API 参考](api.md)：边、顶点、预设、动量、单位及边界。
- [布局约束](layout.md)：主线、外腿顺序、跨接层次及固定坐标冲突。
- [QED 验收报告](qed-tests.md)：测试范围、物理结构断言及视觉限制。
- [开发指南](../CONTRIBUTING.md)：目录、测试和提交检查。
- [开发历史](development-history.md)：按阶段记录的实现过程，早期限制以当前 API 文档为准。

## 项目结构

```text
lib.typ                  正式公开入口
src/                     模型、布局约束、几何、交叉处理与渲染
examples/                可直接编译的 CeTZ 示例
  data/                  示例与测试共享的 QED/QCD 案例
tests/                   数据、几何、布局及物理结构回归断言
scripts/check.py         完整验收与预览生成，另有 PowerShell 版本
docs/                    API、布局、验收与开发历史
output/                  本地生成文件（Git 忽略）
phi4-demo/               独立历史演示，不属于正式 API
```

## 当前边界

这是绘图库，不推导振幅、检查动量守恒或自动生成所有微扰图。QED 三价顶点检查只用于验收案例，不限制用户绘图。

默认布局是确定性的轻量规则，复杂图推荐声明主线与路由。尚不支持通用标签/动量避让、主线共享顶点或完整图布局求解器。交叉缺口只处理无箭头的 wave/wave；弧长与避碰使用有限采样。

`phi4-demo/` 保留旧 theory 接口及专用算法，源码和说明独立；不要与根目录 API 混用。

## 许可证

见 [LICENSE](../LICENSE)。
